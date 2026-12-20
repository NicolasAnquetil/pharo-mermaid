"
I am an attribute of a class in a Mermaid class diagram. Mermaid does not split an attribute into a type and a name, and neither do I: `+List~int~ position` has visibility $+ and text 'List~int~ position', and `-id : int` has the text 'id : int'.
"
Class {
	#name : 'MmdAttribute',
	#superclass : 'MmdMember',
	#instVars : [
		'text'
	],
	#category : 'Mermaid-Model',
	#package : 'Mermaid-Model'
}

{ #category : 'displaying' }
MmdAttribute >> displayString [

	^ self visibilityString , (MmdGenerics toAngleBrackets: text)
]

{ #category : 'accessing' }
MmdAttribute >> text [

	^ text
]

{ #category : 'accessing' }
MmdAttribute >> text: aString [

	text := aString
]
