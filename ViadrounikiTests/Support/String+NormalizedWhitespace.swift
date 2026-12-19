extension String {
    var normalizingWhitespace: String {
        String(map { character in
            character.isWhitespace ? " " : character
        })
    }
}
