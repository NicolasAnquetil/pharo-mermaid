"
I am a subgraph of a Mermaid flowchart, written between `subgraph id [title]` and `end`: an id, a title (my id when none was given), the ids of the nodes declared in me, my own subgraphs, and the direction given by a `direction` statement inside me, or nil.
"
Class {
	#name : 'MmdFlowSubgraph',
	#superclass : 'Object',
	#instVars : [
		'id',
		'title',
		'direction',
		'nodeIds',
		'subgraphs'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'instance creation' }
MmdFlowSubgraph class >> id: aString [

	^ self new id: aString
]

{ #category : 'adding' }
MmdFlowSubgraph >> addNodeId: aString [

	(nodeIds includes: aString) ifFalse: [ nodeIds add: aString ].
	^ aString
]

{ #category : 'adding' }
MmdFlowSubgraph >> addSubgraph: aSubgraph [

	^ subgraphs add: aSubgraph
]

{ #category : 'accessing' }
MmdFlowSubgraph >> allNodeIds [
	"Answer the ids of my nodes and of the nodes of my subgraphs."

	^ Array streamContents: [ :stream | self withAllSubgraphsDo: [ :each | stream nextPutAll: each nodeIds ] ]
]

{ #category : 'accessing' }
MmdFlowSubgraph >> direction [
	"Answer #TB, #BT, #LR, #RL, or nil when none was given."

	^ direction
]

{ #category : 'accessing' }
MmdFlowSubgraph >> direction: aSymbol [

	direction := aSymbol
]

{ #category : 'accessing' }
MmdFlowSubgraph >> id [

	^ id
]

{ #category : 'accessing' }
MmdFlowSubgraph >> id: aString [

	id := aString
]

{ #category : 'initialization' }
MmdFlowSubgraph >> initialize [

	super initialize.
	nodeIds := OrderedCollection new.
	subgraphs := OrderedCollection new
]

{ #category : 'accessing' }
MmdFlowSubgraph >> nodeIds [
	"Answer the ids of the nodes declared directly in me."

	^ nodeIds
]

{ #category : 'printing' }
MmdFlowSubgraph >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: id;
		nextPut: $)
]

{ #category : 'removing' }
MmdFlowSubgraph >> removeNodeId: aString [

	nodeIds remove: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MmdFlowSubgraph >> subgraphs [

	^ subgraphs
]

{ #category : 'accessing' }
MmdFlowSubgraph >> title [
	"Answer my title: my id when none was given."

	^ title ifNil: [ id ]
]

{ #category : 'accessing' }
MmdFlowSubgraph >> title: aStringOrNil [

	title := aStringOrNil
]

{ #category : 'enumerating' }
MmdFlowSubgraph >> withAllSubgraphsDo: aBlock [
	"Evaluate aBlock with me, then with each of my subgraphs, depth first."

	aBlock value: self.
	subgraphs do: [ :each | each withAllSubgraphsDo: aBlock ]
]
