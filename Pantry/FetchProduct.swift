//
//  FetchProduct.swift
//  Pantry
//
//  Created by Aaron Nguyen on 15/10/2025.
//

import Foundation

func fetchProduct(barcode: String, completion: @escaping (String?) -> Void) {
    let urlString: String = "https://world.openfoodfacts.net/api/v2/product/\(barcode).json"
    guard let url = URL(string: urlString) else {
        return
    }
    
    var request = URLRequest(url: url)
    request.setValue("Pantry/1.0 (aaronn72@icloud.com)", forHTTPHeaderField: "User-Agent")
    
    URLSession.shared.dataTask(with: request) { data, response, error in
        guard let data,
              error == nil,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let product = json["product"] as? [String: Any],
              let productName = product["product_name"] as? String else {
            completion(nil)
            return
        }
        
        print("Expiry date: \(product["expiration_date"] ?? "N/A")")
        
        completion(productName)
    }.resume()
}
