import Foundation

struct Coffee { }

let coffees: [Coffee] = []

// A Date?, and nil until you set it
var lastBrewed: Date?

// A Coffee?, because there may be no coffees
let newest = coffees.first

// An Int?, because not all text is a number
let rating = Int("four")
