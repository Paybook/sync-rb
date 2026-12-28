require "paybook/version"
require "httparty"
require "json"

module Paybook
	class Api
		include HTTParty
		base_uri 'https://opendata-api.syncfy.com/v1'

		format :json

		def initialize(api_key)
			@api_key = api_key
		end

		# Credentials travel in the Authorization header and the JSON body, never in the URL.
		def connect(params=nil, method, endpoint)
			params = (params || {}).dup
			api_key = params.delete(:api_key)
			token = params.delete(:token)

			headers = {}
			if token
				headers['Authorization'] = "TOKEN token=#{token}"
			elsif api_key
				headers['Authorization'] = "api_key api_key=#{api_key}"
			end

			if method == 'get'
				response = self.class.get(endpoint, :query => params, :headers => headers)
			elsif method == 'post'
				headers['Content-Type'] = 'application/json'
				response = self.class.post(endpoint, :body => params.to_json, :headers => headers)
			elsif method == 'delete'
				response = self.class.delete(endpoint, :query => params, :headers => headers)
			else
				raise ArgumentError, "unsupported method: #{method}"
			end

			return JSON.parse(response.body)
		end
		
		def get_sites
			data = {
				:api_key => @api_key
			}
			return self.connect(data, 'get', '/catalogues/sites')
		end
		
		def get_sites
			data = {
				:api_key => @api_key
			}
			return self.connect(data, 'get', '/catalogues/sites')
		end
		
		def get_countries
			data = {
				:api_key => @api_key
			}
			return self.connect(data, 'get', '/catalogues/countries')
		end

		def get_site_organizations
			data = {
				:api_key => @api_key
			}
			return self.connect(data, 'get', '/catalogues/site_organizations')
		end

		def user_list
			data = {
				:api_key => @api_key
			}
			return self.connect(data, 'get', '/users')
		end
		
		def create_user(username)
			data = {
				:api_key => @api_key,
				:name => username
			}
			return self.connect(data, 'post', '/users')
		end
		
		def delete_user(id_user)
			data = {
				:api_key => @api_key
			}
			return self.connect(data, 'delete', '/users/' + id_user)
		end
		
		def create_session(id_user)
			data = {
				:api_key => @api_key,
				:id_user => id_user
			}
			return self.connect(data, 'post', '/sessions')
		end
		
		def validate_session(token)
			return self.connect('get', '/sessions/' + token + '/verify')
		end
		
		def delete_session(token)
			return self.connect('delete', '/sessions/' + token)
		end
		
		def register_credentials(id_user, id_site, token, credentials)
			data = {
				:api_key => @api_key,
				:id_site => id_site,
        :id_user => id_user,
				:token => token,
        :credentials => credentials
			}
			return self.connect(data, 'post', '/credentials/pulls')
		end
		
		def get_accounts(token)
			data = {
				:api_key => @api_key,
				:token => token
			}
			return self.connect(data, 'get', '/accounts')
		end
		
		def get_transactions(token)
			data = {
				:api_key => @api_key,
				:token => token
			}
			return self.connect(data, 'get', '/transactions')
		end
		
		def get_attachments(token)
			data = {
				:api_key => @api_key,
				:token => token
			}
			return self.connect(data, 'get', '/attachments')
		end
	end
end
