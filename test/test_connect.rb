require 'minitest/autorun'
require 'paybook'

# Offline: records what would be sent instead of calling the API.
class RecordingApi < Paybook::Api
    Response = Struct.new(:body)
    class << self
        attr_reader :last
        %w[get post delete].each do |verb|
            define_method(verb) do |path, options = {}|
                @last = { :verb => verb, :path => path, :options => options }
                Response.new('{"code":200}')
            end
        end
    end
end

class ConnectTest < Minitest::Test
    def setup
        @api = RecordingApi.new('KEY')
    end

    def sent
        RecordingApi.last
    end

    def test_api_key_goes_in_the_header
        @api.user_list
        assert_equal 'api_key api_key=KEY', sent[:options][:headers]['Authorization']
        assert_empty sent[:options][:query]
    end

    def test_session_token_goes_in_the_header
        @api.get_accounts('TOK')
        assert_equal 'TOKEN token=TOK', sent[:options][:headers]['Authorization']
        assert_empty sent[:options][:query]
    end

    def test_credentials_go_in_the_body
        @api.register_credentials('USER', 'SITE', 'TOK', { 'password' => 'PASS' })
        assert_equal ['post', '/credentials/pulls'], [sent[:verb], sent[:path]]
        assert_nil sent[:options][:query]
        body = JSON.parse(sent[:options][:body])
        assert_equal({ 'password' => 'PASS' }, body['credentials'])
        refute body.key?('api_key')
        refute body.key?('token')
    end

    def test_caller_params_are_not_modified
        params = { :api_key => 'KEY', :name => 'n' }
        @api.connect(params, 'post', '/users')
        assert_equal({ :api_key => 'KEY', :name => 'n' }, params)
    end

    def test_unsupported_method_raises
        assert_raises(ArgumentError) { @api.connect({}, 'patch', '/users') }
    end
end
