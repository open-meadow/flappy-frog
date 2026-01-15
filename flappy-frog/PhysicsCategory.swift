struct PhysicsCategory {
    static let None: UInt32 = 0
    static let All: UInt32 = UInt32.max
    static let frogSprite: UInt32 = 0b1 // 1
    static let pipe: UInt32  = 0b10 // 2
    static let ground: UInt32 = 0b100   // 4
    static let ceiling: UInt32 = 0b1000 // 8
    static let gap: UInt32 = 0b10000    // 16

}
