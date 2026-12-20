"
I am a Mermaid class diagram (`classDiagram`), as plain objects: my classes (MmdClass) in the order they first appear, the relations between them (MmdRelation), the direction the diagram is laid out in (#TB, #BT, #LR or #RL) and an optional title from the front matter.

I know nothing about graphics. Create me from Mermaid text with:

```
MmdClassDiagram parse: 'classDiagram
    Animal <|-- Duck
    Animal : +int age'
```

`parse:` is defined in Mermaid-Parser and signals MmdParseError on invalid text.
"
Class {
	#name : 'MmdClassDiagram',
	#superclass : 'Object',
	#instVars : [
		'title',
		'direction',
		'classes',
		'relations'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'adding' }
MmdClassDiagram >> addRelation: aRelation [

	^ relations add: aRelation
]

{ #category : 'accessing' }
MmdClassDiagram >> classNamed: aString [

	^ classes at: aString
]

{ #category : 'accessing' }
MmdClassDiagram >> classNamed: aString ifAbsent: aBlock [

	^ classes at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
MmdClassDiagram >> classes [
	"Answer my classes in the order they first appeared."

	^ classes values
]

{ #category : 'accessing' }
MmdClassDiagram >> direction [
	"Answer #TB, #BT, #LR or #RL."

	^ direction
]

{ #category : 'accessing' }
MmdClassDiagram >> direction: aSymbol [

	direction := aSymbol
]

{ #category : 'adding' }
MmdClassDiagram >> ensureClassNamed: aString [
	"Answer my class with this name, adding it first if I have none."

	^ classes at: aString ifAbsentPut: [ MmdClass named: aString ]
]

{ #category : 'initialization' }
MmdClassDiagram >> initialize [

	super initialize.
	direction := #TB.
	classes := OrderedDictionary new.
	relations := OrderedCollection new
]

{ #category : 'printing' }
MmdClassDiagram >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: classes size;
		nextPutAll: ' classes, ';
		print: relations size;
		nextPutAll: ' relations)'
]

{ #category : 'accessing' }
MmdClassDiagram >> relations [

	^ relations
]

{ #category : 'accessing' }
MmdClassDiagram >> title [

	^ title
]

{ #category : 'accessing' }
MmdClassDiagram >> title: aString [

	title := aString
]
