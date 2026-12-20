"
I am a link of a Mermaid flowchart, such as `A -->|label| B`: the ids of my source and target nodes, the head at each end (#arrow, #circle, #cross or nil), my line style (#solid, #dotted, #thick or #invisible), an optional label, and my length.

My length is 1 for `-->` and grows with each extra dash, dot or equal sign, as in `---->`: it is the least number of ranks between my nodes.
"
Class {
	#name : 'MmdFlowLink',
	#superclass : 'Object',
	#instVars : [
		'source',
		'target',
		'sourceHead',
		'targetHead',
		'lineStyle',
		'label',
		'length'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'initialization' }
MmdFlowLink >> initialize [

	super initialize.
	lineStyle := #solid.
	targetHead := #arrow.
	length := 1
]

{ #category : 'testing' }
MmdFlowLink >> isInvisible [

	^ lineStyle = #invisible
]

{ #category : 'accessing' }
MmdFlowLink >> label [

	^ label
]

{ #category : 'accessing' }
MmdFlowLink >> label: aStringOrNil [

	label := aStringOrNil
]

{ #category : 'accessing' }
MmdFlowLink >> length [
	"Answer the least number of ranks between my nodes: 1 for -->, 2 for --->."

	^ length
]

{ #category : 'accessing' }
MmdFlowLink >> length: anInteger [

	length := anInteger
]

{ #category : 'accessing' }
MmdFlowLink >> lineStyle [
	"Answer #solid, #dotted, #thick or #invisible."

	^ lineStyle
]

{ #category : 'accessing' }
MmdFlowLink >> lineStyle: aSymbol [

	lineStyle := aSymbol
]

{ #category : 'printing' }
MmdFlowLink >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: source;
		nextPutAll: ' -> ';
		nextPutAll: target;
		nextPut: $)
]

{ #category : 'accessing' }
MmdFlowLink >> source [
	"Answer the id of my source node."

	^ source
]

{ #category : 'accessing' }
MmdFlowLink >> source: aString [

	source := aString
]

{ #category : 'accessing' }
MmdFlowLink >> sourceHead [
	"Answer #arrow, #circle, #cross or nil."

	^ sourceHead
]

{ #category : 'accessing' }
MmdFlowLink >> sourceHead: aSymbolOrNil [

	sourceHead := aSymbolOrNil
]

{ #category : 'accessing' }
MmdFlowLink >> target [
	"Answer the id of my target node."

	^ target
]

{ #category : 'accessing' }
MmdFlowLink >> target: aString [

	target := aString
]

{ #category : 'accessing' }
MmdFlowLink >> targetHead [
	"Answer #arrow, #circle, #cross or nil."

	^ targetHead
]

{ #category : 'accessing' }
MmdFlowLink >> targetHead: aSymbolOrNil [

	targetHead := aSymbolOrNil
]
