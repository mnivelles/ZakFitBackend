import NIOSSL
import Fluent
import FluentMySQLDriver
import JWT
import Vapor

/// configures your application
func configure(_ app: Application) async throws {
  // uncomment to serve files from /Public folder
  // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))
  
  let urlDecoder = URLEncodedFormDecoder(
    configuration: .init(dateDecodingStrategy: .iso8601)
  )
  ContentConfiguration.global.use(urlDecoder: urlDecoder)
  
  app.databases.use(DatabaseConfigurationFactory.mysql(
    hostname: Environment.get("DATABASE_HOST") ?? "localhost",
    port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? MySQLConfiguration.ianaPortNumber,
    username: Environment.get("DATABASE_USERNAME") ?? "vapor_username",
    password: Environment.get("DATABASE_PASSWORD") ?? "vapor_password",
    database: Environment.get("DATABASE_NAME") ?? "vapor_database"
  ), as: .mysql)
  
  app.migrations.add(CreateUserMigration())
  app.migrations.add(CreateWorkoutMigration())
  app.migrations.add(CreateCiqualFoodMigration())
  app.migrations.add(CreateMealMigration())
  app.migrations.add(CreateMealFoodItemMigration())
  app.migrations.add(CreateDailyCalorieGoalMigration())
  app.migrations.add(CreatePhysicalActivityGoalMigration())
  
  try await app.autoMigrate()
  
  // register routes
  try routes(app)
  
  app.passwords.use(.bcrypt)
  
  guard let jwtSecret = Environment.get("JWT_SECRET_KEY") else {
    fatalError("JWT_SECRET_KEY manquant")
  }
  
  await app.jwt.keys.add(hmac: .init(from: jwtSecret),
                         digestAlgorithm: .sha256)
}
