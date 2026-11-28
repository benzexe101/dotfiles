function wikt --description 'Look up a word on Wiktionary'
    set -l word $argv[1]
    set -l lang es
    set -q argv[2]; and set lang $argv[2]
    
    curl -s "https://en.wiktionary.org/api/rest_v1/page/definition/$word" | \
                jq -r --arg lang "$lang" '
            (.[$lang] // empty)
            | to_entries[]
            | "\(.value.partOfSpeech) (\(.key + 1))",
              (.value.definitions[]
               | .definition
               | gsub("<[^>]*>"; "")
               | gsub("\\s+"; " ")
               | gsub("^ | $"; "")
               | "  - " + .)
        '
end
