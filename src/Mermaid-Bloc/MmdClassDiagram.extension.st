Extension { #name : 'MmdClassDiagram' }

{ #category : '*Mermaid-Bloc' }
MmdClassDiagram >> asElement [
	"Answer a Bloc element that draws me."

	^ MmdClassDiagramElement classDiagram: self
]

{ #category : '*Mermaid-Bloc' }
MmdClassDiagram >> defaultWindowTitle [

	^ 'Mermaid class diagram'
]
