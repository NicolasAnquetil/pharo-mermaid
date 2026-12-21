"
I am the abstract Mermaid diagram, as plain objects: what all diagram kinds share, the direction the diagram is laid out in (#TB, #BT, #LR or #RL, #TB by default) and an optional title from the front matter.

My subclasses (MmdFlowchart, MmdClassDiagram) hold their own elements. I know nothing about graphics. Each subclass is created from Mermaid text with its class-side `parse:`, defined in Mermaid-Parser by an MmdParser subclass.
"
Class {
	#name : 'MmdDiagram',
	#superclass : 'Object',
	#instVars : [
		'title',
		'direction'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'accessing' }
MmdDiagram >> direction [
	"Answer #TB, #BT, #LR or #RL."

	^ direction
]

{ #category : 'accessing' }
MmdDiagram >> direction: aSymbol [

	direction := aSymbol
]

{ #category : 'initialization' }
MmdDiagram >> initialize [

	super initialize.
	direction := #TB
]

{ #category : 'accessing' }
MmdDiagram >> title [

	^ title
]

{ #category : 'accessing' }
MmdDiagram >> title: aString [

	title := aString
]
