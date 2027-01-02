// Error: Cannot assign to property: 'coffee' is a 'let' constant
struct Coffee {
    var name: String
}

func rename() {
    let coffee = Coffee(name: "Latte")
    coffee.name = "Flat white"
}
