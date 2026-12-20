"
I am a node of a Mermaid flowchart (MmdFlowchart): an id, the label written in my shape (my id when none was given), my shape, the classes given to me by `class` statements or `:::`, and my own style from `style` statements.

My shape is one of #rectangle `[ ]`, #roundedRectangle `( )`, #stadium `([ ])`, #subroutine `[[ ]]`, #cylinder `[( )]`, #circle `(( ))`, #doubleCircle `((( )))`, #asymmetric `> ]`, #diamond `{ }`, #hexagon `{{ }}`, #parallelogram `[/ /]`, #parallelogramAlt `[\ \]`, #trapezoid `[/ \]` and #trapezoidAlt `[\ /]`.

A style is a Dictionary from a CSS property, such as 'fill' or 'stroke', to its value as written.
"
Class {
	#name : 'MmdFlowNode',
	#superclass : 'Object',
	#instVars : [
		'id',
		'label',
		'shape',
		'classNames',
		'style'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'instance creation' }
MmdFlowNode class >> id: aString [

	^ self new id: aString
]

{ #category : 'adding' }
MmdFlowNode >> addClassName: aString [

	(classNames includes: aString) ifFalse: [ classNames add: aString ].
	^ aString
]

{ #category : 'accessing' }
MmdFlowNode >> classNames [

	^ classNames
]

{ #category : 'testing' }
MmdFlowNode >> hasLabel [

	^ label notNil
]

{ #category : 'accessing' }
MmdFlowNode >> id [

	^ id
]

{ #category : 'accessing' }
MmdFlowNode >> id: aString [

	id := aString
]

{ #category : 'initialization' }
MmdFlowNode >> initialize [

	super initialize.
	shape := #rectangle.
	classNames := OrderedCollection new.
	style := Dictionary new
]

{ #category : 'accessing' }
MmdFlowNode >> label [
	"Answer the text written in me: my id when no label was given."

	^ label ifNil: [ id ]
]

{ #category : 'accessing' }
MmdFlowNode >> label: aStringOrNil [

	label := aStringOrNil
]

{ #category : 'printing' }
MmdFlowNode >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: id;
		nextPut: $)
]

{ #category : 'accessing' }
MmdFlowNode >> shape [
	"Answer one of the symbols my class comment lists."

	^ shape
]

{ #category : 'accessing' }
MmdFlowNode >> shape: aSymbol [

	shape := aSymbol
]

{ #category : 'accessing' }
MmdFlowNode >> style [
	"Answer my own style, from style statements: a Dictionary from a property such as 'fill' to its value."

	^ style
]
