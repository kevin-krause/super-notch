// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SuperNotch",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "SNPermissions", targets: ["SNPermissions"]),
        .library(name: "SNBridges", targets: ["SNBridges"]),
        .library(name: "SNAIProviders", targets: ["SNAIProviders"]),
        .library(name: "SNAssistant", targets: ["SNAssistant"]),
        .library(name: "SNPluginContracts", targets: ["SNPluginContracts"]),
        .library(name: "SNPluginHost", targets: ["SNPluginHost"]),
        .library(name: "SNAppShell", targets: ["SNAppShell"]),
        .executable(name: "SuperNotchApp", targets: ["SuperNotchApp"]),
        .executable(name: "EchoWorkflowPlugin", targets: ["EchoWorkflowPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-testing.git", from: "0.6.0")
    ],
    targets: [
        .target(
            name: "SNPermissions",
            path: "Packages/SNPermissions/Sources/SNPermissions"
        ),
        .target(
            name: "SNBridges",
            dependencies: ["SNPermissions"],
            path: "Packages/SNBridges/Sources/SNBridges"
        ),
        .target(
            name: "SNAIProviders",
            path: "Packages/SNAIProviders/Sources/SNAIProviders"
        ),
        .target(
            name: "SNAssistant",
            dependencies: ["SNAIProviders", "SNBridges", "SNPermissions"],
            path: "Packages/SNAssistant/Sources/SNAssistant"
        ),
        .target(
            name: "SNPluginContracts",
            dependencies: ["SNPermissions"],
            path: "Packages/SNPluginContracts/Sources/SNPluginContracts"
        ),
        .target(
            name: "SNPluginHost",
            dependencies: ["SNPluginContracts"],
            path: "Packages/SNPluginHost/Sources/SNPluginHost"
        ),
        .target(
            name: "SNAppShell",
            dependencies: ["SNAssistant", "SNPluginHost"],
            path: "App/Sources/SNAppShell"
        ),
        .executableTarget(
            name: "SuperNotchApp",
            dependencies: ["SNAppShell"],
            path: "App/Sources/SuperNotchApp"
        ),
        .executableTarget(
            name: "EchoWorkflowPlugin",
            dependencies: ["SNPluginHost"],
            path: "Plugins/EchoWorkflow/Sources"
        ),
        .testTarget(
            name: "SNAssistantTests",
            dependencies: [
                "SNAssistant",
                "SNAIProviders",
                "SNBridges",
                "SNPermissions",
                .product(name: "Testing", package: "swift-testing")
            ],
            path: "Tests/SNAssistantTests"
        ),
        .testTarget(
            name: "SNPluginContractsTests",
            dependencies: [
                "SNPluginContracts",
                "SNPermissions",
                .product(name: "Testing", package: "swift-testing")
            ],
            path: "Tests/SNPluginContractsTests"
        ),
        .testTarget(
            name: "SNPermissionsTests",
            dependencies: [
                "SNPermissions",
                .product(name: "Testing", package: "swift-testing")
            ],
            path: "Tests/SNPermissionsTests"
        ),
        .testTarget(
            name: "SNAppShellTests",
            dependencies: [
                "SNAppShell",
                .product(name: "Testing", package: "swift-testing")
            ],
            path: "Tests/SNAppShellTests"
        ),
        .testTarget(
            name: "SNPluginHostTests",
            dependencies: [
                "SNPluginHost",
                "SNPluginContracts",
                "SNPermissions",
                .product(name: "Testing", package: "swift-testing")
            ],
            path: "Tests/SNPluginHostTests"
        )
    ]
)
