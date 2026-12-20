"
I parse the text of a Mermaid flowchart into an MmdFlowchart. Use me through `MmdFlowchart parse: aString`.

I am a hand-written recursive descent parser, like MmdClassDiagramParser: I read the text a line at a time and stop at the first error with an MmdParseError that gives the line and the column. Statements are written one per line, or separated by `;`.

What I read: an optional front matter (`---` ... `---`, from which I keep only the title), the `flowchart` or `graph` header with an optional direction (TB, TD, BT, LR or RL), then these statements:
- chains of links between nodes: `A[Label] --> B{Choice} -->|yes| C`, with `&` between several nodes: `A & B --> C`
- the node shapes `[ ]` `( )` `([ ])` `[[ ]]` `[( )]` `(( ))` `((( )))` `> ]` `{ }` `{{ }}` `[/ /]` `[\ \]` `[/ \]` `[\ /]`, with plain or ""quoted"" text, and `:::className` after the shape
- the links `---` `-->` `-.-` `-.->` `===` `==>` `~~~`, longer with more dashes, dots or equal signs, with the heads `<` `>` `o` `x`, and a label as `-->|text|` or `-- text -->`
- `subgraph id [Title]` ... `end`, nested or not, and `direction` inside a subgraph; a link to the id of a subgraph links to the subgraph, so I remove the node I made for that id unless it has a text or a shape
- `classDef name fill:#f9f,stroke:#333`, `class A,B name` and `style A fill:#f9f`

The `@{ shape: ... }` syntax, `linkStyle`, `click`, `accTitle` and `accDescr` are not supported yet: I report them as errors, saying so. I keep `openSubgraphs`, the subgraphs whose `end` I have not read yet, innermost last.
"
Class {
	#name : 'MmdFlowchartParser',
	#superclass : 'MmdParser',
	#instVars : [
		'openSubgraphs'
	],
	#category : 'Mermaid-Parser',
	#package : 'Mermaid-Parser'
}

{ #category : 'scanning' }
MmdFlowchartParser >> cleanText: aString [
	"Answer aString without its surrounding spaces, and without the backticks of a markdown string."

	| text |
	text := aString trimBoth.
	(text size >= 2 and: [ text first = $` and: [ text last = $` ] ]) ifTrue: [ text := text copyFrom: 2 to: text size - 1 ].
	^ text
]

{ #category : 'testing' }
MmdFlowchartParser >> isAtLink [

	self atEnd ifTrue: [ ^ false ].
	('-=~<' includes: self peek) ifTrue: [ ^ true ].
	^ ('ox' includes: self peek) and: [ '-=.' includes: (self peekAt: 1) ]
]

{ #category : 'testing' }
MmdFlowchartParser >> isAtWordEnd [

	^ self atEnd or: [ self peek isSeparator or: [ self peek = $; ] ]
]

{ #category : 'parsing' }
MmdFlowchartParser >> linkFrom: aString sourceHead: sourceSymbolOrNil targetHead: targetSymbolOrNil column: anInteger [
	"Answer the link whose line is written aString, such as -- or -.- or ===, between its heads."

	| link minimum |
	link := MmdFlowLink new
		        sourceHead: sourceSymbolOrNil;
		        targetHead: targetSymbolOrNil;
		        yourself.
	minimum := targetSymbolOrNil ifNil: [ 3 ] ifNotNil: [ 2 ].
	(aString size >= minimum and: [ aString allSatisfy: [ :each | each = $- ] ]) ifTrue: [
			^ link
				  lineStyle: #solid;
				  length: aString size - minimum + 1;
				  yourself ].
	(aString size >= minimum and: [ aString allSatisfy: [ :each | each = $= ] ]) ifTrue: [
			^ link
				  lineStyle: #thick;
				  length: aString size - minimum + 1;
				  yourself ].
	(aString size >= 3 and: [ targetSymbolOrNil isNil and: [ aString allSatisfy: [ :each | each = $~ ] ] ]) ifTrue: [
			^ link
				  lineStyle: #invisible;
				  targetHead: nil;
				  length: aString size - 2;
				  yourself ].
	(aString size >= 3 and: [
			 aString first = $- and: [
				 aString last = $- and: [ (aString includes: $.) and: [ aString allSatisfy: [ :each | '-.' includes: each ] ] ] ] ]) ifTrue: [
			^ link
				  lineStyle: #dotted;
				  length: (aString occurrencesOf: $.);
				  yourself ].
	self signalError: 'expected a link such as "-->", "---", "-.->" or "==>"' column: anInteger
]

{ #category : 'parsing' }
MmdFlowchartParser >> parse: aString [
	"Answer the MmdFlowchart aString describes, or signal an MmdParseError."

	diagram := MmdFlowchart new.
	lines := aString lines.
	lineNumber := 0.
	line := ''.
	position := 1.
	openSubgraphs := OrderedCollection new.
	self parseFrontMatter.
	self parseHeader.
	[ self nextLine ] whileTrue: [ self parseStatements ].
	openSubgraphs ifNotEmpty: [ self signalError: 'the subgraph "' , openSubgraphs last id , '" is not closed with "end"' column: 1 ].
	self removeSubgraphNodes.
	^ diagram
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseClassDef [
	"Parse classDef name1,name2 fill:#f9f,stroke:#333"

	| names start style |
	self skipSpaces.
	names := self scanNames.
	self skipSpaces.
	start := position.
	style := self styleFrom: (self scanWhile: [ :character | character ~= $; ]) column: start.
	names do: [ :each | diagram defineClass: each style: style ]
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseClassStatement [
	"Parse class A,B className"

	| ids className |
	self skipSpaces.
	ids := self scanNames.
	self skipSpaces.
	className := self scanWord.
	className isEmpty ifTrue: [ self signalError: 'expected a class name' ].
	ids do: [ :each | (diagram ensureNodeWithId: each) addClassName: className ]
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseEndAt: anInteger [

	openSubgraphs ifEmpty: [ self signalError: '"end" without a subgraph to close' column: anInteger ].
	openSubgraphs removeLast
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseHeader [

	| start word |
	self nextLine ifFalse: [ self signalError: 'expected "flowchart" or "graph"' ].
	start := position.
	word := self scanWhile: [ :character | character isSeparator not and: [ character ~= $; ] ].
	(#( 'flowchart' 'graph' 'flowchart-elk' ) includes: word) ifFalse: [
		self signalError: 'expected "flowchart" or "graph"' column: start ].
	self skipSpaces.
	(self atEnd or: [ self peek = $; ]) ifFalse: [ diagram direction: self scanDirection ].
	self skipSpaces.
	self peek = $; ifFalse: [ ^ self expectEndOfLine ].
	position := position + 1.
	self skipSpaces.
	self atEnd ifFalse: [ self parseStatements ]
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseLink [
	"Parse a link such as -->, <-.->, ==>|label| or -- label -->. Answer an MmdFlowLink without its nodes."

	| start sourceHead body targetHead link |
	start := position.
	sourceHead := self scanHead.
	body := self scanWhile: [ :character | '-=.~' includes: character ].
	targetHead := self scanHead.
	(targetHead isNil and: [ (#( '--' '==' '-.' ) includes: body) and: [ self peek = Character space ] ]) ifTrue: [
		^ self parseLinkWithTextAfter: body sourceHead: sourceHead column: start ].
	link := self
		        linkFrom: body
		        sourceHead: sourceHead
		        targetHead: targetHead
		        column: start.
	self skipSpaces.
	self peek = $| ifTrue: [ link label: self scanPipedText ].
	^ link
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseLinkChain [
	"Parse nodes linked one to the next, such as A --> B & C -.-> D."

	| sources |
	sources := self parseNodeGroup.
	[
		self skipSpaces.
		self isAtLink ] whileTrue: [
			| link targets |
			link := self parseLink.
			self skipSpaces.
			targets := self parseNodeGroup.
			sources do: [ :source |
					targets do: [ :target |
							diagram addLink: (link copy
									 source: source;
									 target: target;
									 yourself) ] ].
			sources := targets ]
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseLinkWithTextAfter: anOpening sourceHead: aSymbolOrNil column: anInteger [
	"Parse the rest of a link written with its label inside, such as -- label --> or -. label .->, after its opening (--, == or -.)."

	| closing close label body |
	closing := anOpening = '-.'
		           ifTrue: [ '.-' ]
		           ifFalse: [ anOpening ].
	close := line findString: closing startingAt: position.
	close = 0 ifTrue: [ self signalError: 'the link text is not closed with "' , closing , '"' column: anInteger ].
	label := self cleanText: (line copyFrom: position to: close - 1).
	position := close.
	body := self scanWhile: [ :character | '-=.' includes: character ].
	anOpening = '-.' ifTrue: [ body := '-' , body ].
	^ (self
		   linkFrom: body
		   sourceHead: aSymbolOrNil
		   targetHead: self scanHead
		   column: anInteger)
		  label: label;
		  yourself
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseNode [
	"Parse a node id with its optional shape and :::class. Answer the id."

	| id node |
	id := self scanIdentifier.
	id isEmpty ifTrue: [ self signalExpectedNode ].
	node := diagram ensureNodeWithId: id.
	(openSubgraphs notEmpty and: [ diagram allSubgraphs noneSatisfy: [ :each | each nodeIds includes: id ] ]) ifTrue: [
		openSubgraphs last addNodeId: id ].
	(self peekString: '@{') ifTrue: [ self signalExpectedNode ].
	self parseShapeOf: node.
	(self peekString: ':::') ifTrue: [
			| className |
			position := position + 3.
			className := self scanIdentifier.
			className isEmpty ifTrue: [ self signalError: 'expected a class name after ":::"' ].
			node addClassName: className ].
	^ id
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseNodeGroup [
	"Parse one node, or several separated by &. Answer their ids."

	| ids |
	ids := OrderedCollection with: self parseNode.
	[
		self skipSpaces.
		self peek = $& ] whileTrue: [
			position := position + 1.
			self skipSpaces.
			ids add: self parseNode ].
	^ ids
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseShapeOf: aNode [
	"Parse the shape and text that may follow the id of aNode, as in A[Text] or A{Text}."

	| shape |
	shape := self shapes detect: [ :each | self peekString: each first ] ifNone: [ ^ self ].
	position := position + shape first size.
	shape second ifNil: [ ^ self parseSlantedShapeOf: aNode opening: shape first ].
	aNode
		shape: shape third;
		label: (self scanTextUpTo: shape second)
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseSlantedShapeOf: aNode opening: aString [
	"Parse the text of [/Text/], [\Text\], [/Text\] or [\Text/]: the character before ] tells the shape."

	| start text close slant |
	start := position.
	self peek = $"
		ifTrue: [
				text := self cleanText: self scanQuoted.
				slant := self peek.
				(('/\' includes: slant) and: [ (self peekAt: 1) = $] ]) ifFalse: [ self signalError: 'expected "/]" or "\]"' ].
				position := position + 2 ]
		ifFalse: [
				close := line indexOf: $] startingAt: position.
				(close > start and: [ '/\' includes: (line at: close - 1) ]) ifFalse: [
					self signalError: 'the node text is not closed with "/]" or "\]"' column: start ].
				slant := line at: close - 1.
				text := self cleanText: (line copyFrom: start to: close - 2).
				position := close + 1 ].
	aNode
		label: text;
		shape: (aString last = slant
				 ifTrue: [
						 aString last = $/
							 ifTrue: [ #parallelogram ]
							 ifFalse: [ #parallelogramAlt ] ]
				 ifFalse: [
						 aString last = $/
							 ifTrue: [ #trapezoid ]
							 ifFalse: [ #trapezoidAlt ] ])
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseStatement [
	"Parse one statement, from its first character that is not a space."

	| start word |
	start := position.
	word := self scanIdentifier.
	word isEmpty ifTrue: [ self signalExpectedNode ].
	self isAtWordEnd ifTrue: [
			word = 'subgraph' ifTrue: [ ^ self parseSubgraph ].
			word = 'end' ifTrue: [ ^ self parseEndAt: start ].
			word = 'direction' ifTrue: [ ^ self parseSubgraphDirection ].
			word = 'classDef' ifTrue: [ ^ self parseClassDef ].
			word = 'class' ifTrue: [ ^ self parseClassStatement ].
			word = 'style' ifTrue: [ ^ self parseStyle ] ].
	((self unsupportedKeywords includes: word) and: [ self isAtWordEnd or: [ self peek = $: ] ]) ifTrue: [
		self signalError: '"' , word , '" is not supported yet' column: start ].
	position := start.
	self parseLinkChain
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseStatements [
	"Parse the statements of the current line, separated by semicolons."

	[
		self parseStatement.
		self skipSpaces.
		self atEnd ] whileFalse: [
			self peek = $; ifFalse: [ self signalError: 'unexpected "' , (line copyFrom: position to: line size) , '"' ].
			position := position + 1.
			self skipSpaces.
			self atEnd ifTrue: [ ^ self ] ]
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseStyle [
	"Parse style A fill:#f9f,stroke:#333"

	| id start |
	self skipSpaces.
	start := position.
	id := self scanIdentifier.
	id isEmpty ifTrue: [ self signalError: 'expected a node id' ].
	self skipSpaces.
	start := position.
	(diagram ensureNodeWithId: id) style addAll: (self styleFrom: (self scanWhile: [ :character | character ~= $; ]) column: start)
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseSubgraph [
	"Parse subgraph id, subgraph id[Title], subgraph followed by a quoted title, or subgraph Some title."

	| start id title subgraph |
	self skipSpaces.
	start := position.
	self atEnd ifTrue: [ self signalError: 'expected the id or the title of the subgraph' ].
	self peek = $"
		ifTrue: [ id := title := self cleanText: self scanQuoted ]
		ifFalse: [
				id := self scanIdentifier.
				id isEmpty ifTrue: [ self signalError: 'expected the id or the title of the subgraph' ].
				self skipSpaces.
				self peek = $[
					ifTrue: [
							position := position + 1.
							title := self scanTextUpTo: ']' ]
					ifFalse: [
							self isAtWordEnd ifFalse: [
									id := title := (line copyFrom: start to: line size) trimBoth.
									position := line size + 1 ] ] ].
	subgraph := MmdFlowSubgraph id: id.
	subgraph title: title.
	openSubgraphs ifEmpty: [ diagram addSubgraph: subgraph ] ifNotEmpty: [ openSubgraphs last addSubgraph: subgraph ].
	openSubgraphs addLast: subgraph
]

{ #category : 'parsing' }
MmdFlowchartParser >> parseSubgraphDirection [

	| direction |
	self skipSpaces.
	direction := self scanDirection.
	openSubgraphs ifEmpty: [ diagram direction: direction ] ifNotEmpty: [ openSubgraphs last direction: direction ]
]

{ #category : 'parsing' }
MmdFlowchartParser >> removeSubgraphNodes [
	"A link such as A --> one, where one is the id of a subgraph, links to the subgraph: remove the node I made for one, unless it was given a text or a shape."

	diagram allSubgraphs do: [ :subgraph |
			(diagram nodeWithId: subgraph id ifAbsent: [ nil ]) ifNotNil: [ :node |
				(node hasLabel or: [ node shape ~= #rectangle ]) ifFalse: [ diagram removeNodeWithId: subgraph id ] ] ]
]

{ #category : 'scanning' }
MmdFlowchartParser >> scanDirection [

	| start word |
	start := position.
	word := self scanWhile: [ :character | character isLetter ].
	^ self directions at: word ifAbsent: [ self signalError: 'expected TB, TD, BT, LR or RL' column: start ]
]

{ #category : 'scanning' }
MmdFlowchartParser >> scanHead [
	"Scan the head at either end of a link: < or > (#arrow), o (#circle) or x (#cross). Answer nil when there is none. An o or an x followed by a letter or a digit is the start of a node id, not a head."

	| head |
	self atEnd ifTrue: [ ^ nil ].
	('<>' includes: self peek) ifTrue: [
			position := position + 1.
			^ #arrow ].
	('ox' includes: self peek) ifFalse: [ ^ nil ].
	(self peekAt: 1) ifNotNil: [ :next | next isAlphaNumeric ifTrue: [ ^ nil ] ].
	head := self peek = $o
		        ifTrue: [ #circle ]
		        ifFalse: [ #cross ].
	position := position + 1.
	^ head
]

{ #category : 'scanning' }
MmdFlowchartParser >> scanNames [
	"Scan names separated by commas, such as A,B,C."

	| start names |
	start := position.
	names := (self scanWord substrings: ',') collect: [ :each | each trimBoth ].
	names isEmpty ifTrue: [ self signalError: 'expected a name' column: start ].
	^ names
]

{ #category : 'scanning' }
MmdFlowchartParser >> scanPipedText [
	"Scan the label of a link written between bars, as in -->|label|."

	| start close |
	start := position.
	close := line indexOf: $| startingAt: position + 1.
	close = 0 ifTrue: [ self signalError: 'the link text is not closed with "|"' column: start ].
	position := close + 1.
	^ self cleanText: ((self cleanText: (line copyFrom: start + 1 to: close - 1)) copyWithout: $")
]

{ #category : 'scanning' }
MmdFlowchartParser >> scanTextUpTo: aString [
	"Scan the text of a node or a title up to aString, which closes it, and move past aString. The text may be quoted."

	| start close text |
	start := position.
	self peek = $" ifTrue: [
			text := self scanQuoted.
			(self peekString: aString) ifFalse: [ self signalError: 'expected "' , aString , '"' ].
			position := position + aString size.
			^ self cleanText: text ].
	close := line findString: aString startingAt: position.
	close = 0 ifTrue: [ self signalError: 'the text is not closed with "' , aString , '"' column: start ].
	text := line copyFrom: position to: close - 1.
	position := close + aString size.
	^ self cleanText: text
]

{ #category : 'scanning' }
MmdFlowchartParser >> scanWord [
	"Scan up to the next space or semicolon."

	^ self scanWhile: [ :character | character isSeparator not and: [ character ~= $; ] ]
]

{ #category : 'accessing' }
MmdFlowchartParser >> shapes [
	"Answer the opening and closing delimiters of the node shapes, with their names, the longest openings first. The slanted shapes have no single closing: see parseSlantedShapeOf:opening:."

	^ #( #( '(((' ')))' #doubleCircle ) #( '((' '))' #circle ) #( '([' '])' #stadium ) #( '[[' ']]' #subroutine )
	     #( '[(' ')]' #cylinder ) #( '{{' '}}' #hexagon ) #( '[/' nil nil ) #( '[\' nil nil ) #( '(' ')' #roundedRectangle )
	     #( '[' ']' #rectangle ) #( '{' '}' #diamond ) #( '>' ']' #asymmetric ) )
]

{ #category : 'errors' }
MmdFlowchartParser >> signalExpectedNode [

	(self peekString: '@{') ifTrue: [ self signalError: 'the shape syntax "@{ }" is not supported yet' ].
	self signalError: 'expected a node id'
]

{ #category : 'parsing' }
MmdFlowchartParser >> styleFrom: aString column: anInteger [
	"Answer a Dictionary of the properties written in aString, such as fill:#f9f,stroke:#333. Commas between parentheses, as in rgb(1,2,3), do not separate properties."

	| parts current depth style |
	parts := OrderedCollection new.
	current := WriteStream on: String new.
	depth := 0.
	aString do: [ :character |
			(character = $, and: [ depth = 0 ])
				ifTrue: [
						parts add: current contents.
						current := WriteStream on: String new ]
				ifFalse: [
						character = $( ifTrue: [ depth := depth + 1 ].
						character = $) ifTrue: [ depth := depth - 1 ].
						current nextPut: character ] ].
	parts add: current contents.
	style := Dictionary new.
	parts do: [ :each |
			| colon |
			each trimBoth ifNotEmpty: [
					colon := each indexOf: $:.
					colon = 0 ifTrue: [ self signalError: 'expected a style such as "fill:#f9f"' column: anInteger ].
					style at: (each first: colon - 1) trimBoth put: (each allButFirst: colon) trimBoth ] ].
	style ifEmpty: [ self signalError: 'expected a style such as "fill:#f9f"' column: anInteger ].
	^ style
]

{ #category : 'accessing' }
MmdFlowchartParser >> unsupportedKeywords [
	"Statements of Mermaid flowcharts I do not read yet."

	^ #( 'linkStyle' 'click' 'accTitle' 'accDescr' )
]
