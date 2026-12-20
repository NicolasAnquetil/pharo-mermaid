"
I am a Mermaid flowchart (`flowchart` or `graph`), as plain objects: my nodes (MmdFlowNode) in the order they first appear, the links between them (MmdFlowLink), my subgraphs (MmdFlowSubgraph, only the outermost ones; each knows its own), the styles of my `classDef` statements by class name, the direction the chart is laid out in (#TB, #BT, #LR or #RL) and an optional title from the front matter.

I know nothing about graphics. Create me from Mermaid text with:

```
MmdFlowchart parse: 'flowchart LR
    A[Start] --> B{Is it?}
    B -->|Yes| C[OK]
    B -- No --> D[End]'
```

`parse:` is defined in Mermaid-Parser and signals MmdParseError on invalid text.
"
Class {
	#name : 'MmdFlowchart',
	#superclass : 'Object',
	#instVars : [
		'title',
		'direction',
		'nodes',
		'links',
		'subgraphs',
		'classDefinitions'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'adding' }
MmdFlowchart >> addLink: aLink [

	^ links add: aLink
]

{ #category : 'adding' }
MmdFlowchart >> addSubgraph: aSubgraph [

	^ subgraphs add: aSubgraph
]

{ #category : 'accessing' }
MmdFlowchart >> allSubgraphs [
	"Answer all my subgraphs, each before the ones it contains."

	^ Array streamContents: [ :stream | subgraphs do: [ :each | each withAllSubgraphsDo: [ :subgraph | stream nextPut: subgraph ] ] ]
]

{ #category : 'accessing' }
MmdFlowchart >> classDefinitions [
	"Answer the styles of my classDef statements, by class name."

	^ classDefinitions
]

{ #category : 'adding' }
MmdFlowchart >> defineClass: aString style: aDictionary [
	"Add the properties of aDictionary to the style of the class named aString."

	(classDefinitions at: aString ifAbsentPut: [ Dictionary new ]) addAll: aDictionary
]

{ #category : 'accessing' }
MmdFlowchart >> direction [
	"Answer #TB, #BT, #LR or #RL."

	^ direction
]

{ #category : 'accessing' }
MmdFlowchart >> direction: aSymbol [

	direction := aSymbol
]

{ #category : 'adding' }
MmdFlowchart >> ensureNodeWithId: aString [
	"Answer my node with this id, adding it first if I have none."

	^ nodes at: aString ifAbsentPut: [ MmdFlowNode id: aString ]
]

{ #category : 'initialization' }
MmdFlowchart >> initialize [

	super initialize.
	direction := #TB.
	nodes := OrderedDictionary new.
	links := OrderedCollection new.
	subgraphs := OrderedCollection new.
	classDefinitions := Dictionary new
]

{ #category : 'accessing' }
MmdFlowchart >> links [

	^ links
]

{ #category : 'accessing' }
MmdFlowchart >> nodeWithId: aString [

	^ nodes at: aString
]

{ #category : 'accessing' }
MmdFlowchart >> nodeWithId: aString ifAbsent: aBlock [

	^ nodes at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
MmdFlowchart >> nodes [
	"Answer my nodes in the order they first appeared."

	^ nodes values
]

{ #category : 'printing' }
MmdFlowchart >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: nodes size;
		nextPutAll: ' nodes, ';
		print: links size;
		nextPutAll: ' links)'
]

{ #category : 'removing' }
MmdFlowchart >> removeNodeWithId: aString [
	"Remove my node with this id, from me and from my subgraphs. Links to it stay."

	nodes removeKey: aString ifAbsent: [ ^ self ].
	self allSubgraphs do: [ :each | each removeNodeId: aString ]
]

{ #category : 'accessing' }
MmdFlowchart >> styleOf: aNode [
	"Answer the style aNode is drawn with: the classDef named default, then those of its classes, then its own style, each overriding the ones before."

	| style |
	style := Dictionary new.
	classDefinitions at: 'default' ifPresent: [ :each | style addAll: each ].
	aNode classNames do: [ :each | classDefinitions at: each ifPresent: [ :definition | style addAll: definition ] ].
	style addAll: aNode style.
	^ style
]

{ #category : 'accessing' }
MmdFlowchart >> subgraphWithId: aString ifAbsent: aBlock [

	^ self allSubgraphs detect: [ :each | each id = aString ] ifNone: aBlock
]

{ #category : 'accessing' }
MmdFlowchart >> subgraphs [
	"Answer my outermost subgraphs."

	^ subgraphs
]

{ #category : 'accessing' }
MmdFlowchart >> title [

	^ title
]

{ #category : 'accessing' }
MmdFlowchart >> title: aString [

	title := aString
]
