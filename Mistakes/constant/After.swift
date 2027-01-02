struct Coffee {
    var name: String
}

func rename() {
    var coffee = Coffee(name: "Latte")
    coffee.name = "Flat white"
}
