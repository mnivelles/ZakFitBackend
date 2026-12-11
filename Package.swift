// swift-tools-version:6.3
import PackageDescription

let package = Package(
  name: "ZakFitBackend",
  platforms: [
    .macOS(.v13)
  ],
  dependencies: [
    // 💧 A server-side Swift web framework.
    .package(url: "https://github.com/vapor/vapor.git", from: "4.122.4"),
    // 🗄 An ORM for SQL and NoSQL databases.
    .package(url: "https://github.com/vapor/fluent.git", from: "4.13.0"),
    // 🐬 Fluent driver for MySQL.
    .package(url: "https://github.com/vapor/fluent-mysql-driver.git", from: "4.8.0"),
    // 🔵 Non-blocking, event-driven networking for Swift. Used for custom executors
    .package(url: "https://github.com/apple/swift-nio.git", from: "2.105.0"),
    
    .package(url: "https://github.com/vapor/jwt.git", from: "5.0.0")
  ],
  targets: [
    .executableTarget(
      name: "ZakFitBackend",
      dependencies: [
        .product(name: "Fluent", package: "fluent"),
        .product(name: "FluentMySQLDriver", package: "fluent-mysql-driver"),
        .product(name: "Vapor", package: "vapor"),
        .product(name: "NIOCore", package: "swift-nio"),
        .product(name: "NIOPosix", package: "swift-nio"),
        
        .product(name: "JWT", package: "jwt")
      ],
      resources: [
        .copy("Resources/table_ciqual.csv")
      ],
      swiftSettings: swiftSettings
    ),
    .testTarget(
      name: "ZakFitBackendTests",
      dependencies: [
        .target(name: "ZakFitBackend"),
        .product(name: "VaporTesting", package: "vapor"),
      ],
      swiftSettings: swiftSettings
    )
  ]
)

var swiftSettings: [SwiftSetting] { [
  .enableUpcomingFeature("ExistentialAny"),
  .enableUpcomingFeature("InternalImportsByDefault"),
  .enableUpcomingFeature("MemberImportVisibility"),
  .enableUpcomingFeature("InferIsolatedConformances"),
  .enableUpcomingFeature("ImmutableWeakCaptures"),
] }
