"
I parse the text of a Mermaid class diagram into an MmdClassDiagram. Use me through `MmdClassDiagram parse: aString`.

I am a hand-written recursive descent parser. Mermaid is written one statement per line, so I read the text a line at a time (`nextLine`, which skips blank lines and `%%` comments) and scan each line character by character from `position`. I stop at the first error with an MmdParseError that gives the line and the column.

What I read: an optional front matter (`---` ... `---`, from which I keep only the title), the `classDiagram` header, then these statements:
- `direction TB` (or BT, LR, RL; TD means TB)
- `class Name`, `class Name~Generic~`, `class Name <<annotation>>`, `class Name {` with one member or `<<annotation>>` per line until `}`
- `<<annotation>> Name`
- `Name : member`
- `Left ""card"" <|-- ""card"" Right : label`, with any of the left ends `<|` `*` `o` `<`, the lines `--` and `..`, and the right ends `|>` `*` `o` `>`
- `Name` alone, which declares the class

Notes, namespaces, styles, links, callbacks, class labels, backtick names and lollipop interfaces are not supported yet: I report them as errors, saying so.
"
Class {
	#name : 'MmdClassDiagramParser',
	#superclass : 'MmdParser',
	#category : 'Mermaid-Parser',
	#package : 'Mermaid-Parser'
}

{ #category : 'scanning' }
MmdClassDiagramParser >> expectIdentifier [

	| name |
	name := self scanIdentifier.
	name isEmpty ifTrue: [ self signalUnsupportedOrExpectedName ].
	^ name
]

{ #category : 'members' }
MmdClassDiagramParser >> memberFrom: aString [
	"Answer the attribute or method aString declares, such as +String owner, -id : int, +deposit(amount) bool or someAbstractMethod()*."

	| rest visibility classifier open close returnType |
	rest := aString.
	(rest notEmpty and: [ '+-#~' includes: rest first ]) ifTrue: [
			visibility := rest first.
			rest := rest allButFirst ].
	(rest notEmpty and: [ '$*' includes: rest last ]) ifTrue: [
			classifier := rest last = $$
				              ifTrue: [ #static ]
				              ifFalse: [ #abstract ].
			rest := rest allButLast ].
	rest := rest trimBoth.
	open := rest indexOf: $(.
	close := rest lastIndexOf: $).
	(open > 0 and: [ close > open ]) ifFalse: [
			^ MmdAttribute new
				  visibility: visibility;
				  classifier: classifier;
				  text: rest;
				  yourself ].
	returnType := (rest allButFirst: close) trimBoth.
	^ MmdMethod new
		  visibility: visibility;
		  classifier: classifier;
		  name: (rest first: open - 1) trimBoth;
		  parameters: (rest copyFrom: open + 1 to: close - 1) trimBoth;
		  returnType: (returnType isEmpty
				   ifTrue: [ nil ]
				   ifFalse: [ returnType ]);
		  yourself
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parse: aString [
	"Answer the MmdClassDiagram aString describes, or signal an MmdParseError."

	diagram := MmdClassDiagram new.
	lines := aString lines.
	lineNumber := 0.
	line := ''.
	position := 1.
	self parseFrontMatter.
	self parseHeader.
	[ self nextLine ] whileTrue: [ self parseStatement ].
	^ diagram
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseAnnotationStatement [
	"Parse <<annotation>> ClassName."

	| annotation |
	annotation := self scanAnnotation.
	self skipSpaces.
	(diagram ensureClassNamed: self expectIdentifier) addAnnotation: annotation.
	self expectEndOfLine
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseBodyOf: aClass [
	"Parse the lines of a class body, one member or annotation each, up to the line holding }."

	| openingLine |
	openingLine := lineNumber.
	[ self nextLine ] whileTrue: [
			self peek = $} ifTrue: [
					position := position + 1.
					^ self expectEndOfLine ].
			(self peekString: '<<')
				ifTrue: [
						aClass addAnnotation: self scanAnnotation.
						self expectEndOfLine ]
				ifFalse: [ aClass addMember: (self memberFrom: self restOfLine trimBoth) ] ].
	lineNumber := openingLine.
	line := lines at: lineNumber.
	self signalError: 'the body of class ' , aClass name , ' is not closed with "}"' column: (line indexOf: ${)
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseClassStatement [
	"Parse what follows the keyword class: a name, an optional generic, an optional annotation and an optional body."

	| class |
	self skipSpaces.
	class := diagram ensureClassNamed: self expectIdentifier.
	self peek = $~ ifTrue: [ class generic: self scanGeneric ].
	self skipSpaces.
	(self peekString: '<<') ifTrue: [
			class addAnnotation: self scanAnnotation.
			self skipSpaces ].
	(self peekString: ':::') ifTrue: [ self signalError: 'styles (":::") are not supported yet' ].
	self peek = $[ ifTrue: [ self signalError: 'class labels ("[...]") are not supported yet' ].
	self peek = ${ ifFalse: [ ^ self expectEndOfLine ].
	position := position + 1.
	self skipSpaces.
	self peek = $} ifTrue: [
			position := position + 1.
			^ self expectEndOfLine ].
	self expectEndOfLine.
	self parseBodyOf: class
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseDirection [

	| start word |
	self skipSpaces.
	start := position.
	word := self scanIdentifier.
	diagram direction:
		(self directions at: word ifAbsent: [ self signalError: 'expected TB, BT, LR or RL after "direction"' column: start ]).
	self expectEndOfLine
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseHeader [

	| start word |
	self nextLine ifFalse: [ self signalError: 'expected "classDiagram"' ].
	start := position.
	word := self scanWhile: [ :character | character isSeparator not ].
	(#( 'classDiagram' 'classDiagram-v2' ) includes: word) ifFalse: [ self signalError: 'expected "classDiagram"' column: start ].
	self expectEndOfLine
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseRelationFrom: leftName [

	| relation rightName label |
	relation := MmdRelation new left: leftName.
	self peek = $" ifTrue: [
			relation leftCardinality: self scanQuoted.
			self skipSpaces ].
	self scanRelationInto: relation.
	self skipSpaces.
	self peek = $" ifTrue: [
			relation rightCardinality: self scanQuoted.
			self skipSpaces ].
	rightName := self expectIdentifier.
	relation right: rightName.
	self skipSpaces.
	self peek = $:
		ifTrue: [
				position := position + 1.
				label := self restOfLine trimBoth.
				label ifNotEmpty: [ relation label: label ] ]
		ifFalse: [ self expectEndOfLine ].
	diagram
		ensureClassNamed: leftName;
		ensureClassNamed: rightName;
		addRelation: relation
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseStatement [
	"Parse the statement on the current line, from its first character that is not a space."

	| start word |
	(self peekString: '<<') ifTrue: [ ^ self parseAnnotationStatement ].
	start := position.
	word := self scanIdentifier.
	word isEmpty ifTrue: [ self signalUnsupportedOrExpectedName ].
	word = 'class' ifTrue: [ ^ self parseClassStatement ].
	word = 'direction' ifTrue: [ ^ self parseDirection ].
	(self unsupportedKeywords includes: word) ifTrue: [ self signalError: '"' , word , '" is not supported yet' column: start ].
	self parseStatementOnClassNamed: word
]

{ #category : 'parsing' }
MmdClassDiagramParser >> parseStatementOnClassNamed: aString [
	"Parse what follows a class name at the start of a statement: nothing, a member after a colon, or a relation."

	self skipSpaces.
	self atEnd ifTrue: [ ^ diagram ensureClassNamed: aString ].
	self peek = $: ifFalse: [ ^ self parseRelationFrom: aString ].
	position := position + 1.
	self skipSpaces.
	self atEnd ifTrue: [ self signalError: 'expected a member after ":"' ].
	(diagram ensureClassNamed: aString) addMember: (self memberFrom: self restOfLine trimBoth)
]

{ #category : 'scanning' }
MmdClassDiagramParser >> scanAnnotation [
	"Scan <<annotation>> and answer the annotation without its brackets."

	| start close |
	start := position.
	close := line indexOfSubCollection: '>>' startingAt: position + 2.
	close = 0 ifTrue: [ self signalError: 'the annotation is not closed with ">>"' column: start ].
	position := close + 2.
	^ (line copyFrom: start + 2 to: close - 1) trimBoth
]

{ #category : 'scanning' }
MmdClassDiagramParser >> scanGeneric [
	"Scan a generic such as ~Shape~ or ~List~int~~ and answer it without its outer tildes."

	| start token |
	start := position.
	token := self scanWhile: [ :character | character isSeparator not and: [ ('{<:[' includes: character) not ] ].
	(token size >= 3 and: [ token last = $~ ]) ifFalse: [ self signalError: 'expected a generic such as ~Type~' column: start ].
	^ token copyFrom: 2 to: token size - 1
]

{ #category : 'parsing' }
MmdClassDiagramParser >> scanLeftHead [
	"Scan the end drawn at the left class of a relation, if any."

	(self peekString: '<|') ifTrue: [
			position := position + 2.
			^ #inheritance ].
	self peek = $* ifTrue: [
			position := position + 1.
			^ #composition ].
	(self peek = $o and: [ #( $- $. ) includes: (self peekAt: 1) ]) ifTrue: [
			position := position + 1.
			^ #aggregation ].
	self peek = $< ifTrue: [
			position := position + 1.
			^ #association ].
	^ nil
]

{ #category : 'parsing' }
MmdClassDiagramParser >> scanRelationInto: aRelation [
	"Scan a relation arrow such as <|--, *-- or ..> into aRelation."

	| start |
	start := position.
	(self peekString: '()') ifTrue: [ self signalError: 'lollipop interfaces ("()") are not supported yet' ].
	aRelation leftHead: self scanLeftHead.
	(self peekString: '--')
		ifTrue: [ aRelation lineStyle: #solid ]
		ifFalse: [
				(self peekString: '..')
					ifTrue: [ aRelation lineStyle: #dashed ]
					ifFalse: [ self signalError: 'expected ":" or a relation such as "<|--", "-->" or "..>"' column: start ] ].
	position := position + 2.
	(self peekString: '()') ifTrue: [ self signalError: 'lollipop interfaces ("()") are not supported yet' ].
	aRelation rightHead: self scanRightHead
]

{ #category : 'parsing' }
MmdClassDiagramParser >> scanRightHead [
	"Scan the end drawn at the right class of a relation, if any."

	(self peekString: '|>') ifTrue: [
			position := position + 2.
			^ #inheritance ].
	self peek = $* ifTrue: [
			position := position + 1.
			^ #composition ].
	(self peek = $o and: [ (self peekAt: 1) isNil or: [ (self isIdentifierCharacterAt: position + 1) not ] ]) ifTrue: [
			position := position + 1.
			^ #aggregation ].
	self peek = $> ifTrue: [
			position := position + 1.
			^ #association ].
	^ nil
]

{ #category : 'errors' }
MmdClassDiagramParser >> signalUnsupportedOrExpectedName [
	"No class name where one was expected: say so, or say that the syntax found instead is not supported yet."

	self peek = $` ifTrue: [ self signalError: 'class names in backticks are not supported yet' ].
	(self peekString: '()') ifTrue: [ self signalError: 'lollipop interfaces ("()") are not supported yet' ].
	self signalError: 'expected a class name'
]

{ #category : 'constants' }
MmdClassDiagramParser >> unsupportedKeywords [
	"Statements of Mermaid class diagrams I do not read yet."

	^ #( 'note' 'namespace' 'style' 'classDef' 'cssClass' 'click' 'link' 'callback' 'accTitle' 'accDescr' )
]
