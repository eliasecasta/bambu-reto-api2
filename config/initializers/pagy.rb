# Pagy initializer - require safely and set defaults after initialization
# We attempt to require Pagy and the backend; if the gem is not available
# (for example in constrained environments), we log a warning and continue.
begin
  require 'pagy'
  # Require backend so controllers can include `Pagy::Backend` safely.
  require 'pagy/backend'
rescue LoadError
  Rails.logger.warn "Pagy gem not available"
end

# Set sane default items per page when Pagy is loaded. Use `after_initialize`
# as a fallback for environments where Pagy constants might not be ready
# at boot time.
if defined?(Pagy) && defined?(Pagy::VARS)
  Pagy::VARS[:items] = 25
else
  Rails.application.config.after_initialize do
    if defined?(Pagy) && defined?(Pagy::VARS)
      Pagy::VARS[:items] = 25
    end
  end
end
