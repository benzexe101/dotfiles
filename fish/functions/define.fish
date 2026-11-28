function define
    set word $argv[1]
    curl -s "https://api.dictionaryapi.dev/api/v2/entries/en/$word" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if isinstance(data, dict):
    print('Word not found.')
    sys.exit()
for entry in data:
    print('\n=== ' + entry.get('word','').upper() + ' ===')
    for meaning in entry.get('meanings', []):
        print('\n[' + meaning.get('partOfSpeech','') + ']')
        for i, d in enumerate(meaning.get('definitions', [])[:3], 1):
            print(str(i) + '. ' + d['definition'])
            if d.get('example'):
                print('   ex: ' + d['example'])
        syns = meaning.get('synonyms', [])
        if syns:
            print('synonyms: ' + ', '.join(syns[:5]))
"
end
