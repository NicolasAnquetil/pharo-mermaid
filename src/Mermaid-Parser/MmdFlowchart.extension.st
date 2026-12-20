Extension { #name : 'MmdFlowchart' }

{ #category : '*Mermaid-Parser' }
MmdFlowchart class >> parse: aString [
	"Answer the flowchart aString describes, or signal an MmdParseError."

	^ MmdFlowchartParser new parse: aString
]
