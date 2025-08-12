//
//  ContentViewModel.swift
//  RunLoopDemoApp
//
//  Created by Наталья Мазур on 4.08.25.
//

import Foundation
import UIKit

class ContentViewModel: ObservableObject {
    
    func generateContent(useAutoreleasepool: Bool) {
        for _ in 0..<5000 {
            if useAutoreleasepool {
                autoreleasepool {
                    let _ = UIImage(named: "big_image")
                }
            } else {
                // high memory usage because UIImage marked as autoreleased
                // RunLoop can't sleep while all the images in cycle are not created
                let _ = UIImage(named: "big_image")
            }
        }
    }
}
