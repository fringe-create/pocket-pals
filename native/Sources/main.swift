import Cocoa
if CommandLine.arguments.contains("--stress") {
    stressTest()
} else if CommandLine.arguments.contains("--test") {
    runTests()
} else {
    let app = NSApplication.shared
    let controller = Controller()
    controller.smoke = CommandLine.arguments.contains("--smoke")
    app.setActivationPolicy(controller.smoke ? .accessory : .regular)
    app.delegate = controller
    app.run()
}
