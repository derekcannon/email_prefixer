require 'email_prefixer/version'
require 'email_prefixer/configuration'
require 'email_prefixer/interceptor'

# Only load the railtie when Rails is fully loaded and ready
if defined?(Rails) && defined?(Rails::Railtie)
  require 'email_prefixer/railtie'
end

module EmailPrefixer
  class << self
    def configure
      yield configuration
      configuration
    end

    def configuration
      @configuration ||= EmailPrefixer::Configuration.new
    end
  end
end
