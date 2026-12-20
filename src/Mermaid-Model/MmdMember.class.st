"
I am a member of a class in a Mermaid class diagram, an attribute (MmdAttribute) or a method (MmdMethod).

- visibility: the character Mermaid uses, $+ (public), $- (private), $# (protected) or $~ (package), or nil when none is given.
- classifier: #static (written `$` at the end of the member), #abstract (written `*`), or nil.

`displayString` answers the text drawn for me, generics in angle brackets. Static members are drawn underlined and abstract ones in italics: that is the renderer's job, through isStatic and isAbstract.
"
Class {
	#name : 'MmdMember',
	#superclass : 'Object',
	#instVars : [
		'visibility',
		'classifier'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'accessing' }
MmdMember >> classifier [
	"Answer #static, #abstract or nil."

	^ classifier
]

{ #category : 'accessing' }
MmdMember >> classifier: aSymbolOrNil [

	classifier := aSymbolOrNil
]

{ #category : 'displaying' }
MmdMember >> displayString [
	"Answer the text drawn for me, generics in angle brackets."

	^ self subclassResponsibility
]

{ #category : 'testing' }
MmdMember >> isAbstract [

	^ classifier = #abstract
]

{ #category : 'testing' }
MmdMember >> isMethod [

	^ false
]

{ #category : 'testing' }
MmdMember >> isStatic [

	^ classifier = #static
]

{ #category : 'printing' }
MmdMember >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self displayString;
		nextPut: $)
]

{ #category : 'accessing' }
MmdMember >> visibility [
	"Answer $+, $-, $# or $~, or nil when no visibility is given."

	^ visibility
]

{ #category : 'accessing' }
MmdMember >> visibility: aCharacterOrNil [

	visibility := aCharacterOrNil
]

{ #category : 'displaying' }
MmdMember >> visibilityString [

	^ visibility ifNil: [ '' ] ifNotNil: [ :character | character asString ]
]
