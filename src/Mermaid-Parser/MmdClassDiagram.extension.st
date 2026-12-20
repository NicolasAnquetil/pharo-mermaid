Extension { #name : 'MmdClassDiagram' }

{ #category : '*Mermaid-Parser' }
MmdClassDiagram class >> parse: aString [
	"Answer the class diagram aString describes, or signal an MmdParseError."

	^ MmdClassDiagramParser new parse: aString
]
