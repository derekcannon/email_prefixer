module EmailPrefixer
  class Railtie < ::Rails::Railtie
    initializer 'email_prefixer.configure_defaults' do |app|
      config = EmailPrefixer.configure do |config|
        config.application_name ||= if app.class.respond_to?(:module_parent_name)
            app.class.module_parent_name
          else
            app.class.parent_name
          end
        config.stage_name ||= Rails.env
        config.builder ||= EmailPrefixer::Configuration::DEFAULT_BUILDER
      end
      
      # Store configuration for later use
      app.config.email_prefixer_config = config
    end
    
    # Rails 7.2+ compatibility: completely avoid any ActionMailer interaction during initialization
    # The application will need to manually register the interceptor when it's ready
  end
end

# Add a class method to ActionMailer::Base for manual interceptor registration
# This avoids all initialization timing issues
if defined?(ActionMailer) && defined?(ActionMailer::Base)
  ActionMailer::Base.class_eval do
    def self.register_email_prefixer_interceptor
      return unless defined?(Rails) && Rails.application.config.respond_to?(:email_prefixer_config)
      
      config = Rails.application.config.email_prefixer_config
      interceptor = EmailPrefixer::Interceptor.new(config)
      
      if respond_to?(:register_interceptor)
        register_interceptor(interceptor)
      end
    rescue => e
      Rails.logger.warn "EmailPrefixer: Failed to register interceptor: #{e.message}" if defined?(Rails.logger)
    end
  end
end
