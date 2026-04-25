import Foundation

struct DefaultIngredientData {
    let name: String
    let category: String
    let defaultUnit: String
    let expiryDurationDays: Int
}

// swiftlint:disable function_body_length type_body_length
enum DefaultIngredients {
    static let all: [DefaultIngredientData] = [
        // MARK: - Protein (Hewani + Nabati)
        DefaultIngredientData(name: "Mackerel", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Beef Tongue", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Chicken Skin", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Gourami Fish", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Beef Ribs", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Chicken Gizzard & Liver", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Chicken Breast Fillet", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Catfish", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Lamb Leg", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Mixed Seafood", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Dory Fish", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Tuna Fillet", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Beef Brisket", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Ground Beef", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Skipjack Tuna", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Dried Anchovy", category: "Protein", defaultUnit: "gram", expiryDurationDays: 90),
        DefaultIngredientData(name: "Quail Eggs", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Lamb Bones", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Oxtail", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Chicken Thigh", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 3),
        DefaultIngredientData(name: "Tilapia", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Lamb Ribs", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Chicken Thigh Fillet", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Chicken Wings", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Ground Chicken", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Short Mackerel", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Milkfish", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Egg", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 21),
        DefaultIngredientData(name: "Pomfret Fish", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Beef Sirloin", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Squid", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Fish Paste", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Shrimp", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Dried Squid", category: "Protein", defaultUnit: "gram", expiryDurationDays: 90),
        DefaultIngredientData(name: "Chicken Tail", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Beef Tripe", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Red Snapper", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Beef Sausage", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Beef Galbi", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Beef Shank", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Salmon", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Pangasius Fish", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 2),
        DefaultIngredientData(name: "Sliced Beef", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Beef Tenderloin", category: "Protein", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Beef Lung", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Chicken Intestine", category: "Protein", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Salted Egg", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 30),
        DefaultIngredientData(name: "Crab Stick", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Meatball", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 3),
        DefaultIngredientData(name: "Frozen Meatball", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 30),
        DefaultIngredientData(name: "Tempeh", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 3),
        DefaultIngredientData(name: "Red Kidney Beans", category: "Protein", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Tofu", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "White Tofu", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Mung Beans", category: "Protein", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Yellow Tofu", category: "Protein", defaultUnit: "pcs", expiryDurationDays: 5),

        // MARK: - Vegetables (Sayur)
        DefaultIngredientData(name: "Horenzo Spinach", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Carrot", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 14),
        DefaultIngredientData(name: "Green Tomato", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Shimeji Mushroom", category: "Vegetables", defaultUnit: "pack", expiryDurationDays: 5),
        DefaultIngredientData(name: "Corn", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Baby Potato", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 21),
        DefaultIngredientData(name: "Eggplant", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Cucumber", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Cuciwis", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Yellow Bell Pepper", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Beetroot", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Wood Ear Mushroom", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Green Bell Pepper", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Romaine Lettuce", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Spinach", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Green Beans", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Purple Sweet Potato", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Celery", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Oyster Mushroom", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Pak Choy", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Kaffir Lime", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Red Bell Pepper", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Zucchini", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Kimchi", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Cherry Tomato", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Broccoli", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Napa Cabbage", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Cabbage", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Kale", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Cassava", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Purple Cabbage", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Bean Sprouts", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Taro", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 14),
        DefaultIngredientData(name: "Jicama", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Cauliflower", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Red Onion Bombay", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Microgreens", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Water Spinach", category: "Vegetables", defaultUnit: "bunch", expiryDurationDays: 2),
        DefaultIngredientData(name: "Long Beans", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Edamame", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Potato", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 21),
        DefaultIngredientData(name: "Tomato", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Cassava Leaves", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 2),
        DefaultIngredientData(name: "Mustard Greens", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Straw Mushroom", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Young Jackfruit", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "White Radish", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Bilimbi", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Chayote", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Olives", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Lime", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Pumpkin", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 14),
        DefaultIngredientData(name: "Sweet Potato", category: "Vegetables", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Leunca", category: "Vegetables", defaultUnit: "gram", expiryDurationDays: 3),

        // MARK: - Fruits (Buah)
        DefaultIngredientData(name: "Guava", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Melon", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "White Dragon Fruit", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Green Grapes", category: "Fruits", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Pomegranate", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Blueberries", category: "Fruits", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Longan", category: "Fruits", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Apple", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 21),
        DefaultIngredientData(name: "Kiwi", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Pear", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Banana", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Mango", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Pineapple", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Papaya", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Watermelon", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Dates", category: "Fruits", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Orange", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Lemon", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Soursop", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 3),
        DefaultIngredientData(name: "Peaches", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Avocado", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Coconut", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Grapes", category: "Fruits", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Plantain", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Pomelo", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Star Fruit", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Dragon Fruit", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Raspberry", category: "Fruits", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Mangosteen", category: "Fruits", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Strawberries", category: "Fruits", defaultUnit: "gram", expiryDurationDays: 5),

        // MARK: - Spices (Bumbu)
        DefaultIngredientData(name: "Beef Bouillon Powder", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chicken Bouillon Powder", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Bay Leaf", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 365),
        DefaultIngredientData(name: "Dried Shrimp", category: "Spices", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Orange Zest", category: "Spices", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Large Green Chili", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Tamarind", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Kaffir Lime Leaf", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Garlic", category: "Spices", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Asam Kandis", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Curly Red Chili", category: "Spices", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Black Pepper", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Palm Sugar", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Large Red Chili", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Galangal", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Mushroom Bouillon", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Turmeric Leaf", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "White Base Seasoning", category: "Spices", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Mint Leaf", category: "Spices", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Curly Green Chili", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Melinjo Leaf", category: "Spices", defaultUnit: "gram", expiryDurationDays: 3),
        DefaultIngredientData(name: "Shallot", category: "Spices", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "White Pepper", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chinese Celery", category: "Spices", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Salt", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "White Sugar", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Ginger", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 21),
        DefaultIngredientData(name: "Cumin Seeds", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Peanuts", category: "Spices", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Candlenut", category: "Spices", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Kaempferia", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Coriander Seeds", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Kluwek", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 365),
        DefaultIngredientData(name: "Turmeric", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Coconut Milk", category: "Spices", defaultUnit: "ml", expiryDurationDays: 3),
        DefaultIngredientData(name: "Lemongrass", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 14),
        DefaultIngredientData(name: "Shrimp Paste", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Onion", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 30),
        DefaultIngredientData(name: "Scallion", category: "Spices", defaultUnit: "bunch", expiryDurationDays: 5),
        DefaultIngredientData(name: "Basil Leaf", category: "Spices", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Cilantro", category: "Spices", defaultUnit: "gram", expiryDurationDays: 5),
        DefaultIngredientData(name: "Pandan Leaf", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Banana Leaf", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Bird's Eye Chili", category: "Spices", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Yellow Base Seasoning", category: "Spices", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Red Base Seasoning", category: "Spices", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Cumin Powder", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Green Bird's Eye Chili", category: "Spices", defaultUnit: "gram", expiryDurationDays: 7),

        // MARK: - Sauce (Condiments)
        DefaultIngredientData(name: "BBQ Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 180),
        DefaultIngredientData(name: "Baking Powder", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Tom Yum Paste", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Butter", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Chili Powder", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chicken Stock", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 7),
        DefaultIngredientData(name: "Apple Cider Vinegar", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Balsamic Vinegar", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Distilled Vinegar", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Dijon Mustard", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Light Soy Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Fish Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Sweet Soy Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Cheddar Cheese", category: "Dairy", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Mozzarella Cheese", category: "Dairy", defaultUnit: "gram", expiryDurationDays: 14),
        DefaultIngredientData(name: "Sliced Cheese", category: "Dairy", defaultUnit: "pcs", expiryDurationDays: 30),
        DefaultIngredientData(name: "Cream Cheese Spread", category: "Dairy", defaultUnit: "gram", expiryDurationDays: 30),
        DefaultIngredientData(name: "Condensed Milk", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Lemon Juice", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 30),
        DefaultIngredientData(name: "Honey", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Kewpie Mayonnaise", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Mayonnaise", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Margarine", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 90),
        DefaultIngredientData(name: "Coconut Oil", category: "Oil & Fat", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Olive Oil", category: "Oil & Fat", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Sesame Oil", category: "Oil & Fat", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Vegetable Oil", category: "Oil & Fat", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Caesar Dressing", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 90),
        DefaultIngredientData(name: "Roasted Sesame Dressing", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 90),
        DefaultIngredientData(name: "Worcestershire Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chili Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 180),
        DefaultIngredientData(name: "Teriyaki Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Oyster Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Tomato Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 180),
        DefaultIngredientData(name: "Blueberry Jam", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chocolate Spread", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Green Tea Spread", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Peanut Butter", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Cheese Spread", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 90),
        DefaultIngredientData(name: "Srikaya Jam", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 90),
        DefaultIngredientData(name: "Baking Soda", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Tomato Paste", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Balado Seasoning", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Curry Paste", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Bangkok Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 180),
        DefaultIngredientData(name: "Black Pepper Sauce", category: "Sauce", defaultUnit: "ml", expiryDurationDays: 180),
        DefaultIngredientData(name: "Marinasi Seasoning", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Seasoned Flour", category: "Sauce", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Paprika Powder", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),

        // MARK: - Dairy
        DefaultIngredientData(name: "Greek Yogurt", category: "Dairy", defaultUnit: "gram", expiryDurationDays: 14),
        DefaultIngredientData(name: "Heavy Cream", category: "Dairy", defaultUnit: "ml", expiryDurationDays: 7),
        DefaultIngredientData(name: "Pasteurized Milk", category: "Dairy", defaultUnit: "ml", expiryDurationDays: 7),
        DefaultIngredientData(name: "UHT Milk", category: "Dairy", defaultUnit: "ml", expiryDurationDays: 180),
        DefaultIngredientData(name: "Low Fat Yogurt", category: "Dairy", defaultUnit: "gram", expiryDurationDays: 14),

        // MARK: - Grains (Makanan Kering - grains/rice/noodles)
        DefaultIngredientData(name: "Basmati Rice", category: "Grains", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Rice", category: "Grains", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Rice Vermicelli", category: "Grains", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Oats", category: "Grains", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Quinoa", category: "Grains", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Bread", category: "Grains", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Cereal", category: "Grains", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Instant Noodles", category: "Grains", defaultUnit: "pcs", expiryDurationDays: 180),
        DefaultIngredientData(name: "Shirataki Noodles", category: "Grains", defaultUnit: "gram", expiryDurationDays: 30),

        // MARK: - Noodles & Pasta
        DefaultIngredientData(name: "Egg Noodles", category: "Noodles & Pasta", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Fettuccine", category: "Noodles & Pasta", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Macaroni", category: "Noodles & Pasta", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Spaghetti", category: "Noodles & Pasta", defaultUnit: "gram", expiryDurationDays: 365),

        // MARK: - Nuts & Seeds
        DefaultIngredientData(name: "Almonds", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Walnuts", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Cashews", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Chia Seeds", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Flax Seeds", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Pumpkin Seeds", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Sesame Seeds", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Sunflower Seeds", category: "Nuts & Seeds", defaultUnit: "gram", expiryDurationDays: 180),

        // MARK: - Baking
        DefaultIngredientData(name: "Rice Flour", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Cornstarch", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Cake Flour", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Bread Flour", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Breadcrumbs", category: "Baking", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "All Purpose Flour", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Panko", category: "Baking", defaultUnit: "gram", expiryDurationDays: 180),
        DefaultIngredientData(name: "Cocoa Powder", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Matcha Powder", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Dark Chocolate Bar", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Milk Chocolate Bar", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chocolate Sprinkles", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chocolate Chips", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Dried Raisins", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Dried Cranberries", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Powdered Sugar", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Palm Sugar Powder", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Vanilla Extract", category: "Baking", defaultUnit: "ml", expiryDurationDays: 365),
        DefaultIngredientData(name: "Instant Espresso Powder", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Sourdough Starter", category: "Baking", defaultUnit: "gram", expiryDurationDays: 7),
        DefaultIngredientData(name: "Yeast", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Protein Powder", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Jelly Powder", category: "Baking", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Shredded Coconut", category: "Baking", defaultUnit: "gram", expiryDurationDays: 180),

        // MARK: - Herbs
        DefaultIngredientData(name: "Oregano", category: "Herbs", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Parsley", category: "Herbs", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Rosemary", category: "Herbs", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Sage", category: "Herbs", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Thyme", category: "Herbs", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Italian Seasoning", category: "Herbs", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Fresh Basil", category: "Herbs", defaultUnit: "gram", expiryDurationDays: 5),

        // MARK: - Other (Makanan Kering misc)
        DefaultIngredientData(name: "Star Anise", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 365),
        DefaultIngredientData(name: "Cloves", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Chili Flakes", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Cinnamon Powder", category: "Spices", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Cinnamon Stick", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 365),
        DefaultIngredientData(name: "Nutmeg", category: "Spices", defaultUnit: "pcs", expiryDurationDays: 365),
        DefaultIngredientData(name: "Popcorn Kernels", category: "Other", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Tea", category: "Other", defaultUnit: "gram", expiryDurationDays: 365),
        DefaultIngredientData(name: "Nori", category: "Other", defaultUnit: "pcs", expiryDurationDays: 365),
        DefaultIngredientData(name: "Dimsum Wrapper", category: "Other", defaultUnit: "pcs", expiryDurationDays: 7),
        DefaultIngredientData(name: "Tofu Skin", category: "Other", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Bean Curd Sheet", category: "Other", defaultUnit: "pcs", expiryDurationDays: 5),
        DefaultIngredientData(name: "Ice Cubes", category: "Other", defaultUnit: "gram", expiryDurationDays: 365),
    ]

    /// Ordered list of categories derived from the default ingredient data.
    static let categories: [String] = {
        let order = [
            "Protein", "Vegetables", "Fruits", "Dairy", "Grains",
            "Noodles & Pasta", "Spices", "Herbs", "Sauce",
            "Oil & Fat", "Nuts & Seeds", "Baking", "Other"
        ]
        let found = Set(all.map(\.category))
        // Keep known order, then append any unexpected categories alphabetically
        var result = order.filter { found.contains($0) }
        let extra = found.subtracting(order).sorted()
        result.append(contentsOf: extra)
        return result
    }()

    /// Emoji icon for a given category.
    static func emoji(for category: String) -> String {
        switch category {
        case "Protein": return "🍗"
        case "Vegetables": return "🥕"
        case "Fruits": return "🍎"
        case "Dairy": return "🧀"
        case "Grains": return "🌾"
        case "Noodles & Pasta": return "🍝"
        case "Spices": return "🧄"
        case "Herbs": return "🌿"
        case "Sauce": return "🫙"
        case "Oil & Fat": return "🫒"
        case "Nuts & Seeds": return "🥜"
        case "Baking": return "🧁"
        case "Other": return "🥄"
        default: return "🥄"
        }
    }

    /// Background color hex for a given category.
    static func bgColorHex(for category: String) -> (r: Double, g: Double, b: Double) {
        switch category {
        case "Protein": return (255/255, 243/255, 237/255)
        case "Vegetables": return (240/255, 255/255, 244/255)
        case "Fruits": return (255/255, 240/255, 245/255)
        case "Dairy": return (255/255, 248/255, 225/255)
        case "Grains": return (255/255, 249/255, 235/255)
        case "Noodles & Pasta": return (255/255, 245/255, 230/255)
        case "Spices": return (255/255, 243/255, 230/255)
        case "Herbs": return (235/255, 255/255, 240/255)
        case "Sauce": return (255/255, 238/255, 238/255)
        case "Oil & Fat": return (245/255, 255/255, 235/255)
        case "Nuts & Seeds": return (250/255, 245/255, 230/255)
        case "Baking": return (255/255, 240/255, 248/255)
        default: return (245/255, 245/255, 245/255)
        }
    }
}
// swiftlint:enable function_body_length type_body_length
