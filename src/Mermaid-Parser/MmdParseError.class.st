"
I am signaled when Mermaid text cannot be parsed. I know where: the line and the column, both counted from 1, and the reason without the position. My messageText puts them together: 'Line 3, column 5: expected a class name'.
"
Class {
	#name : 'MmdParseError',
	#superclass : 'Error',
	#instVars : [
		'line',
		'column',
		'reason'
	],
	#category : 'Mermaid-Parser',
	#package : 'Mermaid-Parser'
}

{ #category : 'accessing' }
MmdParseError >> column [

	^ column
]

{ #category : 'accessing' }
MmdParseError >> column: anInteger [

	column := anInteger
]

{ #category : 'accessing' }
MmdParseError >> line [

	^ line
]

{ #category : 'accessing' }
MmdParseError >> line: anInteger [

	line := anInteger
]

{ #category : 'accessing' }
MmdParseError >> messageText [

	^ 'Line {1}, column {2}: {3}' format: {
			  line.
			  column.
			  reason }
]

{ #category : 'accessing' }
MmdParseError >> reason [
	"Answer what went wrong, without the position."

	^ reason
]

{ #category : 'accessing' }
MmdParseError >> reason: aString [

	reason := aString
]
