Extension { #name : 'MmdDiagram' }

{ #category : '*Mermaid-Parser' }
MmdDiagram class >> parse: aString [
	"Answer the diagram aString describes, or signal an MmdParseError."

	^ self parserClass new parse: aString
]

{ #category : '*Mermaid-Parser' }
MmdDiagram class >> parserClass [
	"Answer the MmdParser subclass that reads my kind of diagram."

	^ self subclassResponsibility
]
