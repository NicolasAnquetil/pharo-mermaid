"
I am the common part of the Mermaid parsers: I read the text a line at a time (`nextLine`, which skips blank lines and `%%` comments) and scan each line character by character from `position`, and I report errors as MmdParseError with the line and the column.

My subclasses parse one kind of diagram each: MmdClassDiagramParser and MmdFlowchartParser. They put what they read in `diagram`.

Template: `parse:` makes the diagram with `newDiagram`, reads the front matter, then `parseHeader`, then `parseStatements` on every other line, and ends with `endParsing`. A subclass defines `newDiagram`, `parseHeader`, `parseStatements`, `parseStatement` and `unsupportedKeywords`; `scanDirection` and the scanning methods are shared.
"
Class {
	#name : 'MmdParser',
	#superclass : 'Object',
	#instVars : [
		'diagram',
		'lines',
		'lineNumber',
		'line',
		'position'
	],
	#category : 'Mermaid-Parser',
	#package : 'Mermaid-Parser'
}

{ #category : 'scanning' }
MmdParser >> atEnd [

	^ position > line size
]

{ #category : 'constants' }
MmdParser >> directions [

	^ Dictionary new
		  at: 'TB' put: #TB;
		  at: 'TD' put: #TB;
		  at: 'BT' put: #BT;
		  at: 'LR' put: #LR;
		  at: 'RL' put: #RL;
		  yourself
]

{ #category : 'parsing' }
MmdParser >> endParsing [
	"Check and complete the diagram once every line is read. Nothing to do by default."

	
]

{ #category : 'scanning' }
MmdParser >> expectEndOfLine [

	self skipSpaces.
	self atEnd ifFalse: [ self signalError: 'unexpected "' , (line copyFrom: position to: line size) , '"' ]
]

{ #category : 'scanning' }
MmdParser >> isIdentifierCharacterAt: anInteger [

	| character |
	anInteger > line size ifTrue: [ ^ false ].
	character := line at: anInteger.
	(character isAlphaNumeric or: [ character = $_ ]) ifTrue: [ ^ true ].
	^ character = $- and: [ anInteger < line size and: [ (line at: anInteger + 1) isAlphaNumeric ] ]
]

{ #category : 'parsing' }
MmdParser >> newDiagram [
	"Answer the empty MmdDiagram I fill."

	^ self subclassResponsibility
]

{ #category : 'lines' }
MmdParser >> nextLine [
	"Move to the next line that is neither blank nor a %% comment, positioned on its first character that is not a space. Answer false when there is none."

	[
		lineNumber := lineNumber + 1.
		lineNumber <= lines size ] whileTrue: [
			line := lines at: lineNumber.
			position := 1.
			self skipSpaces.
			(self atEnd or: [ self peekString: '%%' ]) ifFalse: [ ^ true ] ].
	^ false
]

{ #category : 'parsing' }
MmdParser >> parse: aString [
	"Answer the diagram aString describes, or signal an MmdParseError."

	diagram := self newDiagram.
	lines := aString lines.
	lineNumber := 0.
	line := ''.
	position := 1.
	self parseFrontMatter.
	self parseHeader.
	[ self nextLine ] whileTrue: [ self parseStatements ].
	self endParsing.
	^ diagram
]

{ #category : 'parsing' }
MmdParser >> parseFrontMatter [
	"Skip a front matter between two --- lines, keeping its title."

	| start |
	(self nextLine and: [ self restOfLine trimBoth = '---' ]) ifFalse: [
			lineNumber := 0.
			^ self ].
	start := lineNumber.
	[
		lineNumber := lineNumber + 1.
		lineNumber <= lines size ] whileTrue: [
			| text |
			text := (lines at: lineNumber) trimBoth.
			text = '---' ifTrue: [ ^ self ].
			(text beginsWith: 'title:') ifTrue: [ diagram title: (text allButFirst: 6) trimBoth ] ].
	lineNumber := start.
	self signalError: 'the front matter is not closed with ---' column: 1
]

{ #category : 'parsing' }
MmdParser >> parseHeader [
	"Parse the line naming the kind of diagram, with what may follow it."

	^ self subclassResponsibility
]

{ #category : 'parsing' }
MmdParser >> parseStatement [
	"Parse one statement, from its first character that is not a space."

	^ self subclassResponsibility
]

{ #category : 'parsing' }
MmdParser >> parseStatements [
	"Parse the statements of the current line."

	^ self subclassResponsibility
]

{ #category : 'scanning' }
MmdParser >> peek [

	^ self peekAt: 0
]

{ #category : 'scanning' }
MmdParser >> peekAt: anOffset [
	"Answer the character anOffset after the current one, or nil past the end of the line."

	| index |
	index := position + anOffset.
	^ index <= line size
		  ifTrue: [ line at: index ]
		  ifFalse: [ nil ]
]

{ #category : 'scanning' }
MmdParser >> peekString: aString [

	^ (line copyFrom: position to: (position + aString size - 1 min: line size)) = aString
]

{ #category : 'scanning' }
MmdParser >> restOfLine [
	"Answer the rest of the current line and move past it."

	| rest |
	rest := line copyFrom: position to: line size.
	position := line size + 1.
	^ rest
]

{ #category : 'scanning' }
MmdParser >> scanDirection [
	"Scan TB, TD, BT, LR or RL and answer it as a direction symbol."

	| start word |
	start := position.
	word := self scanWhile: [ :character | character isLetter ].
	^ self directions at: word ifAbsent: [ self signalError: 'expected TB, TD, BT, LR or RL' column: start ]
]

{ #category : 'scanning' }
MmdParser >> scanIdentifier [
	"Scan a name: letters, digits, underscores, and dashes between them. Answer it, empty if there is none."

	| start |
	start := position.
	[ self isIdentifierCharacterAt: position ] whileTrue: [ position := position + 1 ].
	^ line copyFrom: start to: position - 1
]

{ #category : 'scanning' }
MmdParser >> scanQuoted [
	"Scan a text between double quotes and answer it without its quotes."

	| start close |
	start := position.
	close := line indexOf: $" startingAt: position + 1.
	close = 0 ifTrue: [ self signalError: 'the quoted text is not closed' column: start ].
	position := close + 1.
	^ line copyFrom: start + 1 to: close - 1
]

{ #category : 'scanning' }
MmdParser >> scanWhile: aBlock [

	| start |
	start := position.
	[ self atEnd not and: [ aBlock value: self peek ] ] whileTrue: [ position := position + 1 ].
	^ line copyFrom: start to: position - 1
]

{ #category : 'errors' }
MmdParser >> signalError: aString [

	self signalError: aString column: position
]

{ #category : 'errors' }
MmdParser >> signalError: aString column: anInteger [

	^ MmdParseError new
		  line: ((lineNumber min: lines size) max: 1);
		  column: anInteger;
		  reason: aString;
		  signal
]

{ #category : 'scanning' }
MmdParser >> skipSpaces [

	self scanWhile: [ :character | character isSeparator ]
]

{ #category : 'accessing' }
MmdParser >> unsupportedKeywords [
	"Answer the statement keywords of my kind of diagram that I do not read yet."

	^ self subclassResponsibility
]
