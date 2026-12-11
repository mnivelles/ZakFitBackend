import Fluent
import Vapor

func routes(_ app: Application) throws {
  app.get { req async in
    "It works!"
  }
  
  try app.register(collection: AuthenticationController())
  try app.register(collection: WorkoutController())
  try app.register(collection: UserController())
  try app.register(collection: CiqualFoodController())
  try app.register(collection: MealController())
  try app.register(collection: DailyCalorieGoalController())
  try app.register(collection: PhysicalActivityGoalController())
  try app.register(collection: DailyMacronutrientGoalController())
  try app.register(collection: StatsController())
}
