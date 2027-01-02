// Crashes: Fatal error: Unexpectedly found nil while unwrapping an Optional value
func show() {
    let price = Double("4,50")
    print(price!)
}
