# Pagy initializer - require safely and set defaults after initialization
begin
	require 'pagy'
	# require backend so controllers can include Pagy::Backend
	require 'pagy/backend'
rescue LoadError
	Rails.logger.warn "Pagy gem not available"
end

if defined?(Pagy) && defined?(Pagy::VARS)
	Pagy::VARS[:items] = 25
else
	Rails.application.config.after_initialize do
		if defined?(Pagy) && defined?(Pagy::VARS)
			Pagy::VARS[:items] = 25
		end
	end
end
