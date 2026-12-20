"
I am a method of a class in a Mermaid class diagram, written `+deposit(amount) bool`: a name ('deposit'), the text between the parentheses ('amount', kept whole, not split into parameters), and an optional return type ('bool', or nil).

I am drawn as Mermaid draws me: `+deposit(amount) : bool`.
"
Class {
	#name : 'MmdMethod',
	#superclass : 'MmdMember',
	#instVars : [
		'name',
		'parameters',
		'returnType'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'displaying' }
MmdMethod >> displayString [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: self visibilityString;
				  nextPutAll: name;
				  nextPut: $(;
				  nextPutAll: (MmdGenerics toAngleBrackets: parameters);
				  nextPut: $).
			  returnType ifNotNil: [
					  stream
						  nextPutAll: ' : ';
						  nextPutAll: (MmdGenerics toAngleBrackets: returnType) ] ]
]

{ #category : 'testing' }
MmdMethod >> isMethod [

	^ true
]

{ #category : 'accessing' }
MmdMethod >> name [

	^ name
]

{ #category : 'accessing' }
MmdMethod >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MmdMethod >> parameters [
	"Answer the text between the parentheses, possibly empty."

	^ parameters
]

{ #category : 'accessing' }
MmdMethod >> parameters: aString [

	parameters := aString
]

{ #category : 'accessing' }
MmdMethod >> returnType [
	"Answer the return type as written, or nil."

	^ returnType
]

{ #category : 'accessing' }
MmdMethod >> returnType: aStringOrNil [

	returnType := aStringOrNil
]
