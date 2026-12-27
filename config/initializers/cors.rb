# Browsers may only call this API from the frontend's own address. To allow
# others, list them in FRONTEND_ORIGINS, separated by commas.
allowed_origins = ENV.fetch("FRONTEND_ORIGINS", "https://123jackcole.github.io").split(",").map(&:strip)
allowed_origins << %r{\Ahttp://(localhost|127\.0\.0\.1):\d+\z} if Rails.env.development?

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(*allowed_origins)
    resource "/api/*", headers: :any, methods: %i[get post put patch delete options head]
  end
end
