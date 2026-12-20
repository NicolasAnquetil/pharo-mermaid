"
I am a class of a Mermaid class diagram: a name, an optional generic type (`class Square~Shape~` has the generic 'Shape', written as in Mermaid, with tildes for nested generics), annotations such as 'interface' (written `<<interface>>` in Mermaid, kept here without the brackets), and members: attributes (MmdAttribute) and methods (MmdMethod), each in the order they were declared.

`displayName` answers my name as it is drawn, generics in angle brackets: `Square<Shape>`.
"
Class {
	#name : 'MmdClass',
	#superclass : 'Object',
	#instVars : [
		'name',
		'generic',
		'annotations',
		'attributes',
		'methods'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'instance creation' }
MmdClass class >> named: aString [

	^ self new name: aString
]

{ #category : 'adding' }
MmdClass >> addAnnotation: aString [
	"Add an annotation such as 'interface', unless I have it already."

	(annotations includes: aString) ifFalse: [ annotations add: aString ].
	^ aString
]

{ #category : 'adding' }
MmdClass >> addMember: aMember [

	aMember isMethod
		ifTrue: [ methods add: aMember ]
		ifFalse: [ attributes add: aMember ].
	^ aMember
]

{ #category : 'accessing' }
MmdClass >> annotations [

	^ annotations
]

{ #category : 'accessing' }
MmdClass >> attributes [

	^ attributes
]

{ #category : 'displaying' }
MmdClass >> displayName [
	"Answer my name as it is drawn: Square<Shape> for class Square~Shape~."

	generic ifNil: [ ^ name ].
	^ name , '<' , (MmdGenerics toAngleBrackets: generic) , '>'
]

{ #category : 'accessing' }
MmdClass >> generic [
	"Answer my generic type as written in Mermaid, without the outer tildes, or nil."

	^ generic
]

{ #category : 'accessing' }
MmdClass >> generic: aString [

	generic := aString
]

{ #category : 'initialization' }
MmdClass >> initialize [

	super initialize.
	annotations := OrderedCollection new.
	attributes := OrderedCollection new.
	methods := OrderedCollection new
]

{ #category : 'accessing' }
MmdClass >> members [
	"Answer my attributes, then my methods, as they are drawn."

	^ attributes , methods
]

{ #category : 'accessing' }
MmdClass >> methods [

	^ methods
]

{ #category : 'accessing' }
MmdClass >> name [

	^ name
]

{ #category : 'accessing' }
MmdClass >> name: aString [

	name := aString
]

{ #category : 'printing' }
MmdClass >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self displayName;
		nextPut: $)
]
