"
I turn Mermaid's tilde notation for generic types into the angle brackets that are drawn: `List~int~` becomes `List<int>` and `List~List~int~~` becomes `List<List<int>>`.

A tilde opens a generic when it follows a name and is followed by one; any other tilde closes the innermost open generic. A tilde with nothing to close is kept as it is.
"
Class {
	#name : 'MmdGenerics',
	#superclass : 'Object',
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'private' }
MmdGenerics class >> isNameCharacter: aCharacter [

	^ aCharacter isAlphaNumeric or: [ aCharacter = $_ ]
]

{ #category : 'private' }
MmdGenerics class >> opensGenericAt: index in: aString [
	"A tilde opens a generic when a name is on both sides of it."

	^ index > 1 and: [
			  index < aString size and: [
				  (self isNameCharacter: (aString at: index - 1)) and: [ self isNameCharacter: (aString at: index + 1) ] ] ]
]

{ #category : 'converting' }
MmdGenerics class >> toAngleBrackets: aString [
	"Answer aString with Mermaid's generic tildes turned into angle brackets: List~List~int~~ becomes List<List<int>>."

	| depth |
	depth := 0.
	^ String streamContents: [ :stream |
			  aString doWithIndex: [ :character :index |
					  character = $~
						  ifFalse: [ stream nextPut: character ]
						  ifTrue: [
								  (self opensGenericAt: index in: aString)
									  ifTrue: [
											  depth := depth + 1.
											  stream nextPut: $< ]
									  ifFalse: [
											  depth > 0
												  ifTrue: [
														  depth := depth - 1.
														  stream nextPut: $> ]
												  ifFalse: [ stream nextPut: character ] ] ] ] ]
]
