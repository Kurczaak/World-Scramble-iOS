//
//  ContentView.swift
//  world scramble
//
//  Created by Michał Kurczak on 31/08/2025.
//

import SwiftUI

struct ContentView: View {
    
    @State private var usedWords = [String]()
    @State private var rootWord = ""
    @State private var newWord = ""
    
    // Errors
    @State private var errorTitle = ""
    @State private var errorMessage = ""
    @State private var showError = false
    
    var body: some View {
        NavigationStack{
            List{
                
                Section{
                    TextField("Enter your word", text: $newWord).onSubmit(addNewWord).textInputAutocapitalization(.never)
                }
                
                Section{
                    ForEach(usedWords, id: \.self){ word in
                        HStack{
                            Image(systemName: "\(word.count).circle")
                            Text(word)
                        }
                    }
                }
            }
            .navigationTitle(rootWord)
        }
        
        .onAppear(perform: startGame)
        .alert(errorTitle, isPresented: $showError){
            Button("Ok"){}
        } message:{
            Text(errorMessage)
        }
    }
    
    private func addNewWord() {
        // lowercase and trim the word, to make sure we don't add duplicate words with case differences
        let answer = newWord.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        // exit if the remaining string is empty or contains only 1 character
        guard answer.count > 1 else {return}
        
        guard isOriginal(word: answer) else{
            wordError(title: "Word used already", message: "Be more original")
            return
        }
        guard isPossible(word: answer) else {
            wordError(title: "Word not possible", message: "You can't spell that word from '\(rootWord)'!")
            return
        }

        guard isReal(word: answer) else {
            wordError(title: "Word not recognized", message: "You can't just make them up, you know!")
            return
        }
        withAnimation{
            usedWords.insert(answer, at: 0)
        }
        newWord = ""
    }
    
    private func startGame(){
        print("Started the game!")
        if let fileURL = Bundle.main.url(forResource:"start", withExtension: ".txt"){
            if let fileContents = try? String(contentsOf: fileURL, encoding:.utf8){
                let words = fileContents.components(separatedBy: "\n")
                
                rootWord = words.randomElement()?
                    .lowercased()
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? "silkworm"
                print(rootWord)
                return
            }
        }
        
        fatalError("Could not load start.txt from bundle.")
    }
    
    private func isOriginal(word: String)-> Bool{
        !usedWords.contains(word)
    }
    
    private func isPossible(word: String)-> Bool{
        var tempWord = rootWord
        
        for letter in word{
            if let pos = tempWord.firstIndex(of: letter){
                tempWord.remove(at:pos)
            } else{
                return false
            }
        }
        return true
    }
    
    private func isReal(word:String)-> Bool{
        let nsRange = NSRange(location: 0, length: word.utf16.count)
        let checker = UITextChecker()
        let misspelledRange = checker.rangeOfMisspelledWord(in: word, range: nsRange, startingAt: 0, wrap: false, language: "en")
        return misspelledRange.location == NSNotFound
    }
    
    private func wordError(title: String, message: String){
        errorTitle = title
        errorMessage = message
        showError = true
    }
}

#Preview {
    ContentView()
}
