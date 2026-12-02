import Fluent
import Vapor

func routes(_ app: Application) throws {
  app.get { req async in
    "It works!"
  }
  
  app.get("hello") { req async -> String in
    "Hello, world!"
  }
  
  try app.register(collection: AuthenticationController())
  try app.register(collection: WorkoutController())
  try app.register(collection: UserController())
  try app.register(collection: CiqualFoodController())
  try app.register(collection: MealController())
}
