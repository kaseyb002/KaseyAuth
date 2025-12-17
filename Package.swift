// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "KaseyAuth",
    platforms: [
        .iOS(.v17),
        .macOS(.v10_15),
        .tvOS(.v13),
        .watchOS(.v6),
    ],
    products: [
        .library(name: "KaseyAuthClient", targets: ["KaseyAuthClient"]),
        .library(name: "KaseyAuthDataStore", targets: ["KaseyAuthDataStore"]),
        .library(name: "KaseyAuthModel", targets: ["KaseyAuthModel"]),
        .library(name: "KaseyAuthScreens", targets: ["KaseyAuthScreens"]),
        .library(name: "KaseyAuthTokenProvider", targets: ["KaseyAuthTokenProvider"]),
        .library(name: "KaseyAuthUI", targets: ["KaseyAuthUI"]),
        .library(name: "KaseyAuth", targets: ["KaseyAuth"]),
    ],
    dependencies: [
        .package(url: "https://github.com/google/GoogleSignIn-iOS", from: "7.0.0"),
        .package(url: "https://github.com/kaseyb002/KaseyHTTP", branch: "main"),
        .package(url: "https://github.com/kaseyb002/KaseyCodableStore", branch: "main"),
        .package(url: "https://github.com/kaseyb002/KaseyExtensions", branch: "main"),
        .package(url: "https://github.com/kaseyb002/KaseyUI", branch: "main"),
        .package(url: "https://github.com/kishikawakatsumi/KeychainAccess", branch: "master"),
    ],
    targets: [
        .target(
            name: "KaseyAuth",
            dependencies: [
                .product(name: "KaseyHTTP", package: "KaseyHTTP"),
                .product(name: "KaseyExtensions", package: "KaseyExtensions"),
            ],
        ),
        .target(
            name: "KaseyAuthClient",
            dependencies: [
                "KaseyAuthModel",
                "KaseyAuthTokenProvider",
                .product(name: "KaseyHTTP", package: "KaseyHTTP"),
                .product(name: "KaseyExtensions", package: "KaseyExtensions"),
            ],
        ),
        .target(
            name: "KaseyAuthDataStore",
            dependencies: [
                "KaseyAuthClient",
                "KaseyAuthModel",
                "KaseyAuthTokenProvider",
                .product(name: "KaseyExtensions", package: "KaseyExtensions"),
            ],
        ),
        .target(
            name: "KaseyAuthModel",
            dependencies: [
                .product(name: "KaseyExtensions", package: "KaseyExtensions"),
            ],
        ),
        .target(
            name: "KaseyAuthScreens",
            dependencies: [
                "KaseyAuthDataStore",
                "KaseyAuthModel",
                "KaseyAuthUI",
                .product(name: "GoogleSignIn", package: "GoogleSignIn-iOS"),
                .product(name: "KaseyExtensions", package: "KaseyExtensions"),
                .product(name: "KaseyUI", package: "KaseyUI"),
            ],
        ),
        .target(
            name: "KaseyAuthTokenProvider",
            dependencies: [
                "KaseyAuthModel",
                .product(name: "KaseyCodableStore", package: "KaseyCodableStore"),
                .product(name: "KaseyExtensions", package: "KaseyExtensions"),
                .product(name: "KeychainAccess", package: "KeychainAccess"),
            ],
        ),
        .target(
            name: "KaseyAuthUI",
            dependencies: [
                "KaseyAuthModel",
                .product(name: "KaseyExtensions", package: "KaseyExtensions"),
                .product(name: "KaseyUI", package: "KaseyUI"),
            ],
        ),
        .testTarget(
            name: "KaseyAuthTests",
            dependencies: ["KaseyAuth"]
        ),
    ]
)
