Extension { #name : 'MmdFlowchart' }

{ #category : '*Mermaid-Bloc' }
MmdFlowchart >> asElement [
	"Answer a Bloc element that draws me."

	^ MmdFlowchartElement flowchart: self
]

{ #category : '*Mermaid-Bloc' }
MmdFlowchart >> defaultWindowTitle [

	^ 'Mermaid flowchart'
]
