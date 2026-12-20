"
I am a relation between two classes of a Mermaid class diagram, as written: `Animal ""1"" <|-- ""*"" Duck : label`.

- left, right: the names of the classes on each side of the arrow, in source order.
- leftHead, rightHead: the decoration drawn at that end: #inheritance (`<|` or `|>`), #composition (`*`), #aggregation (`o`), #association (`<` or `>`), or nil for a plain end. A two-way relation such as `<|--|>` has both.
- lineStyle: #solid (`--`) or #dashed (`..`).
- label: the text after the colon, or nil.
- leftCardinality, rightCardinality: the quoted texts beside each end, such as '1' or '*', or nil.

So `Animal <|-- Duck` (Duck inherits from Animal) has left 'Animal', leftHead #inheritance and right 'Duck'.
"
Class {
	#name : 'MmdRelation',
	#superclass : 'Object',
	#instVars : [
		'left',
		'right',
		'leftHead',
		'rightHead',
		'lineStyle',
		'label',
		'leftCardinality',
		'rightCardinality'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'initialization' }
MmdRelation >> initialize [

	super initialize.
	lineStyle := #solid
]

{ #category : 'testing' }
MmdRelation >> isDashed [

	^ lineStyle = #dashed
]

{ #category : 'accessing' }
MmdRelation >> label [

	^ label
]

{ #category : 'accessing' }
MmdRelation >> label: aStringOrNil [

	label := aStringOrNil
]

{ #category : 'accessing' }
MmdRelation >> left [

	^ left
]

{ #category : 'accessing' }
MmdRelation >> left: aString [

	left := aString
]

{ #category : 'accessing' }
MmdRelation >> leftCardinality [

	^ leftCardinality
]

{ #category : 'accessing' }
MmdRelation >> leftCardinality: aStringOrNil [

	leftCardinality := aStringOrNil
]

{ #category : 'accessing' }
MmdRelation >> leftHead [
	"Answer #inheritance, #composition, #aggregation, #association or nil."

	^ leftHead
]

{ #category : 'accessing' }
MmdRelation >> leftHead: aSymbolOrNil [

	leftHead := aSymbolOrNil
]

{ #category : 'accessing' }
MmdRelation >> lineStyle [
	"Answer #solid or #dashed."

	^ lineStyle
]

{ #category : 'accessing' }
MmdRelation >> lineStyle: aSymbol [

	lineStyle := aSymbol
]

{ #category : 'printing' }
MmdRelation >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: left;
		space;
		nextPutAll: (leftHead ifNil: [ '' ]);
		nextPutAll: (self isDashed
				 ifTrue: [ '..' ]
				 ifFalse: [ '--' ]);
		nextPutAll: (rightHead ifNil: [ '' ]);
		space;
		nextPutAll: right;
		nextPut: $)
]

{ #category : 'accessing' }
MmdRelation >> right [

	^ right
]

{ #category : 'accessing' }
MmdRelation >> right: aString [

	right := aString
]

{ #category : 'accessing' }
MmdRelation >> rightCardinality [

	^ rightCardinality
]

{ #category : 'accessing' }
MmdRelation >> rightCardinality: aStringOrNil [

	rightCardinality := aStringOrNil
]

{ #category : 'accessing' }
MmdRelation >> rightHead [
	"Answer #inheritance, #composition, #aggregation, #association or nil."

	^ rightHead
]

{ #category : 'accessing' }
MmdRelation >> rightHead: aSymbolOrNil [

	rightHead := aSymbolOrNil
]
