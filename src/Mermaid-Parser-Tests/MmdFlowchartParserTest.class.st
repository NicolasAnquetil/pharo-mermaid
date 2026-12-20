"
I test MmdFlowchartParser. Many of my sources come from the examples of Mermaid's flowchart documentation (https://mermaid.js.org/syntax/flowchart.html), each checked against the model it should produce. The syntax not supported yet (the @{ } shapes, linkStyle, click) checks that the error says so, with its line and column.
"
Class {
	#name : 'MmdFlowchartParserTest',
	#superclass : 'TestCase',
	#category : 'Mermaid-Parser-Tests',
	#package : 'Mermaid-Parser-Tests'
}

{ #category : 'helpers' }
MmdFlowchartParserTest >> assertError: aString line: lineInteger column: columnInteger reason: reasonString [

	| error |
	error := [
		         self parse: aString.
		         nil ]
		         on: MmdParseError
		         do: [ :each | each return: each ].
	self assert: error isNotNil description: 'expected an MmdParseError'.
	self assert: error line equals: lineInteger.
	self assert: error column equals: columnInteger.
	self assert: (error reason includesSubstring: reasonString)
]

{ #category : 'helpers' }
MmdFlowchartParserTest >> idsOf: aFlowchart [

	^ (aFlowchart nodes collect: [ :each | each id ]) asArray
]

{ #category : 'helpers' }
MmdFlowchartParserTest >> linksOf: aFlowchart [
	"Answer each link as an array: source, source head, line style, target head, target."

	^ (aFlowchart links collect: [ :each |
			   {
				   each source.
				   each sourceHead.
				   each lineStyle.
				   each targetHead.
				   each target } ]) asArray
]

{ #category : 'helpers' }
MmdFlowchartParserTest >> parse: aString [

	^ MmdFlowchart parse: aString
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testBadDirection [

	self
		assertError: 'flowchart XY'
		line: 1
		column: 11
		reason: 'expected TB, TD, BT, LR or RL'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testBadStyle [

	self
		assertError: 'flowchart LR
    A
    style A red'
		line: 3
		column: 13
		reason: 'expected a style such as "fill:#f9f"'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testChainsAndAmpersands [

	| flowchart |
	flowchart := self parse: 'flowchart TB
    A --> B --> C
    a --> b & c --> d
    X & Y --> Z & W'.
	self assert: (flowchart links collect: [ :each | each source -> each target ]) asArray equals: {
			('A' -> 'B').
			('B' -> 'C').
			('a' -> 'b').
			('a' -> 'c').
			('b' -> 'd').
			('c' -> 'd').
			('X' -> 'Z').
			('X' -> 'W').
			('Y' -> 'Z').
			('Y' -> 'W') }.
	self assert: (self idsOf: flowchart) equals: #( 'A' 'B' 'C' 'a' 'b' 'c' 'd' 'X' 'Y' 'Z' 'W' )
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testClasses [

	| flowchart |
	flowchart := self parse: 'flowchart LR
    A:::someclass --> B
    C --> D
    classDef someclass fill:#f96
    classDef other,third stroke:#333;
    class C,D other
    classDef default fill:#eee
    style D fill:#000'.
	self assert: (flowchart nodeWithId: 'A') classNames asArray equals: #( 'someclass' ).
	self assert: (flowchart nodeWithId: 'C') classNames asArray equals: #( 'other' ).
	self assert: ((flowchart styleOf: (flowchart nodeWithId: 'A')) at: 'fill') equals: '#f96'.
	self assert: ((flowchart styleOf: (flowchart nodeWithId: 'B')) at: 'fill') equals: '#eee'.
	self assert: ((flowchart styleOf: (flowchart nodeWithId: 'C')) at: 'stroke') equals: '#333'.
	self assert: ((flowchart styleOf: (flowchart nodeWithId: 'D')) at: 'fill') equals: '#000'.
	self assert: (flowchart classDefinitions includesKey: 'third')
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testComments [

	| flowchart |
	flowchart := self parse: 'flowchart LR
%% this is a comment A -- text --> B{node}
   A -- text --> B -- text2 --> C'.
	self assert: (self idsOf: flowchart) equals: #( 'A' 'B' 'C' )
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testEndWithoutSubgraph [

	self
		assertError: 'flowchart TB
    a1-->a2
    end'
		line: 3
		column: 5
		reason: '"end" without a subgraph'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testFrontMatterTitle [

	self
		assert: (self parse: '---
title: Node
---
flowchart LR
    id') title
		equals: 'Node'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testHeaderAndDirections [

	self assert: (self parse: 'flowchart') direction equals: #TB.
	self assert: (self parse: 'graph TD') direction equals: #TB.
	self assert: (self parse: 'flowchart BT') direction equals: #BT.
	self assert: (self parse: 'flowchart LR') direction equals: #LR.
	self assert: (self parse: 'graph RL') direction equals: #RL
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testLineBreaksInText [
	"The parser keeps the text as written; the view breaks it at <br>."

	self
		assert: ((self parse: 'flowchart LR
    A[Line one<br>Line two]') nodeWithId: 'A') label
		equals: 'Line one<br>Line two'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testLinkLabels [

	| flowchart |
	flowchart := self parse: 'flowchart LR
    A-- This is the text! ---B
    A---|This is the text|B
    A-->|text|B
    A-- text -->B
    A-. text .-> B
    A == text ==> B'.
	self
		assert: (flowchart links collect: [ :each | each label ]) asArray
		equals: #( 'This is the text!' 'This is the text' 'text' 'text' 'text' 'text' ).
	self
		assert: (flowchart links collect: [ :each | each lineStyle ]) asArray
		equals: #( #solid #solid #solid #solid #dotted #thick ).
	self assert: (flowchart links collect: [ :each | each targetHead ]) asArray equals: #( nil nil #arrow #arrow #arrow #arrow )
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testLinkLengths [

	| flowchart |
	flowchart := self parse: 'flowchart TD
    A --> B
    A ---> B
    A ----> B
    A --- B
    A ---- B
    A -.-> B
    A -..-> B
    A ===> B
    A -- No ----> B'.
	self assert: (flowchart links collect: [ :each | each length ]) asArray equals: #( 1 2 3 1 2 1 2 2 3 )
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testLinkTypes [

	| flowchart |
	flowchart := self parse: 'flowchart LR
    A --> B
    A --- B
    A -.-> B
    A -.- B
    A ==> B
    A === B
    A ~~~ B
    A --o B
    A --x B
    A <--> B
    A o--o B
    A x==x B'.
	self assert: (self linksOf: flowchart) equals: {
			{ 'A'. nil. #solid. #arrow. 'B' }.
			{ 'A'. nil. #solid. nil. 'B' }.
			{ 'A'. nil. #dotted. #arrow. 'B' }.
			{ 'A'. nil. #dotted. nil. 'B' }.
			{ 'A'. nil. #thick. #arrow. 'B' }.
			{ 'A'. nil. #thick. nil. 'B' }.
			{ 'A'. nil. #invisible. nil. 'B' }.
			{ 'A'. nil. #solid. #circle. 'B' }.
			{ 'A'. nil. #solid. #cross. 'B' }.
			{ 'A'. #arrow. #solid. #arrow. 'B' }.
			{ 'A'. #circle. #solid. #circle. 'B' }.
			{ 'A'. #cross. #thick. #cross. 'B' } }
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testLinksWithoutSpaces [

	self assert: (self linksOf: (self parse: 'graph TD;A-->B;B-.->C;')) equals: {
			{ 'A'. nil. #solid. #arrow. 'B' }.
			{ 'B'. nil. #dotted. #arrow. 'C' } }
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testMissingHeader [

	self
		assertError: 'A --> B'
		line: 1
		column: 1
		reason: 'expected "flowchart" or "graph"'.
	self
		assertError: ''
		line: 1
		column: 1
		reason: 'expected "flowchart" or "graph"'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testMissingTarget [

	self
		assertError: 'flowchart LR
    A -->'
		line: 2
		column: 10
		reason: 'expected a node id'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testNestedSubgraphs [

	| flowchart outer |
	flowchart := self parse: 'flowchart LR
  subgraph TOP
    direction TB
    subgraph B1
        i1 -->f1
    end
    subgraph B2
        i2 -->f2
    end
  end
  A --> TOP --> B
  B1 --> B2'.
	self assert: flowchart subgraphs size equals: 1.
	outer := flowchart subgraphs first.
	self assert: (outer subgraphs collect: [ :each | each id ]) asArray equals: #( 'B1' 'B2' ).
	self assert: outer nodeIds isEmpty.
	self assert: outer allNodeIds equals: #( 'i1' 'f1' 'i2' 'f2' ).
	self assert: (flowchart allSubgraphs collect: [ :each | each id ]) equals: #( 'TOP' 'B1' 'B2' ).
	self assert: (self idsOf: flowchart) equals: #( 'i1' 'f1' 'i2' 'f2' 'A' 'B' ).
	self assert: (flowchart links collect: [ :each | each source -> each target ]) asArray equals: {
			('i1' -> 'f1').
			('i2' -> 'f2').
			('A' -> 'TOP').
			('TOP' -> 'B').
			('B1' -> 'B2') }
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testNodeNamedAfterSubgraphWithText [
	"A node with a text keeps its place even if a subgraph has its id."

	self
		assert: (self idsOf: (self parse: 'flowchart LR
    subgraph one
      a
    end
    b --> one[One]'))
		equals: #( 'a' 'b' 'one' )
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testNodeTextGivenOnce [
	"A node keeps its text and shape when it is mentioned again without them."

	| flowchart |
	flowchart := self parse: 'flowchart LR
    A[Start] --> B{Choice}
    B --> A'.
	self assert: (flowchart nodeWithId: 'A') label equals: 'Start'.
	self assert: (flowchart nodeWithId: 'B') shape equals: #diamond
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testNodeWithoutText [

	| flowchart node |
	flowchart := self parse: 'flowchart LR
    id'.
	node := flowchart nodeWithId: 'id'.
	self assert: node label equals: 'id'.
	self deny: node hasLabel.
	self assert: node shape equals: #rectangle
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testQuotedAndMarkdownText [

	| flowchart |
	flowchart := self parse: 'flowchart LR
    id1["This is the (text) in the box"]
    id2["`**Markdown** text`"]
    id3[/"slanted [text]"/]'.
	self assert: (flowchart nodeWithId: 'id1') label equals: 'This is the (text) in the box'.
	self assert: (flowchart nodeWithId: 'id2') label equals: '**Markdown** text'.
	self assert: (flowchart nodeWithId: 'id3') label equals: 'slanted [text]'.
	self assert: (flowchart nodeWithId: 'id3') shape equals: #parallelogram
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testShapes [

	| flowchart |
	flowchart := self parse: 'flowchart LR
    a[rectangle]
    b(rounded)
    c([stadium])
    d[[subroutine]]
    e[(cylinder)]
    f((circle))
    g(((double)))
    h>asymmetric]
    i{diamond}
    j{{hexagon}}
    k[/parallelogram/]
    l[\alt\]
    m[/trapezoid\]
    n[\trapezoid alt/]'.
	self
		assert: (flowchart nodes collect: [ :each | each shape ]) asArray
		equals:
			#( #rectangle #roundedRectangle #stadium #subroutine #cylinder #circle #doubleCircle #asymmetric #diamond #hexagon #parallelogram
			   #parallelogramAlt #trapezoid #trapezoidAlt ).
	self
		assert: (flowchart nodes collect: [ :each | each label ]) asArray
		equals:
			#( 'rectangle' 'rounded' 'stadium' 'subroutine' 'cylinder' 'circle' 'double' 'asymmetric' 'diamond' 'hexagon' 'parallelogram'
			   'alt' 'trapezoid' 'trapezoid alt' )
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testStyles [

	| flowchart |
	flowchart := self parse: 'flowchart LR
    id1(Start)-->id2(Stop)
    style id1 fill:#f9f,stroke:#333,stroke-width:4px
    style id2 fill:rgb(1,2,3),color:#fff,stroke-dasharray: 5 5'.
	self assert: (flowchart nodeWithId: 'id1') style equals: (Dictionary new
			 at: 'fill' put: '#f9f';
			 at: 'stroke' put: '#333';
			 at: 'stroke-width' put: '4px';
			 yourself).
	self assert: ((flowchart nodeWithId: 'id2') style at: 'fill') equals: 'rgb(1,2,3)'.
	self assert: ((flowchart nodeWithId: 'id2') style at: 'stroke-dasharray') equals: '5 5'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testSubgraphSpellingsOfTitle [

	self
		assert: (self parse: 'flowchart TB
    subgraph id1 [One title]
    end') subgraphs first title
		equals: 'One title'.
	self
		assert: (self parse: 'flowchart TB
    subgraph id1["Quoted title"]
    end') subgraphs first title
		equals: 'Quoted title'.
	self
		assert: (self parse: 'flowchart TB
    subgraph Some words
    end') subgraphs first title
		equals: 'Some words'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testSubgraphs [

	| flowchart one two three |
	flowchart := self parse: 'flowchart TB
    c1-->a2
    subgraph one
    a1-->a2
    end
    subgraph two [Second]
    b1-->b2
    end
    subgraph "Third one"
    direction LR
    c1-->c2
    end'.
	self assert: (flowchart subgraphs collect: [ :each | each id ]) asArray equals: #( 'one' 'two' 'Third one' ).
	one := flowchart subgraphs first.
	two := flowchart subgraphs second.
	three := flowchart subgraphs third.
	self assert: one nodeIds asArray equals: #( 'a1' 'a2' ).
	self assert: one title equals: 'one'.
	self assert: two title equals: 'Second'.
	self assert: two nodeIds asArray equals: #( 'b1' 'b2' ).
	self assert: three direction equals: #LR.
	self assert: three nodeIds asArray equals: #( 'c1' 'c2' ).
	self assert: flowchart direction equals: #TB
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testTextAfterStatement [

	self
		assertError: 'flowchart LR
    A --> B C'
		line: 2
		column: 13
		reason: 'unexpected "C"'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testUnclosedLinkText [

	self
		assertError: 'flowchart LR
    A -->|label B'
		line: 2
		column: 10
		reason: 'not closed with "|"'.
	self
		assertError: 'flowchart LR
    A -- label B'
		line: 2
		column: 7
		reason: 'not closed with "--"'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testUnclosedNodeText [

	self
		assertError: 'flowchart LR
    A[Start --> B'
		line: 2
		column: 7
		reason: 'not closed with "]"'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testUnclosedSubgraph [

	self
		assertError: 'flowchart TB
    subgraph one
    a1-->a2'
		line: 3
		column: 1
		reason: 'the subgraph "one" is not closed with "end"'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testUnknownLink [

	self
		assertError: 'flowchart LR
    A -=> B'
		line: 2
		column: 7
		reason: 'expected a link'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testUnsupportedSyntax [

	self
		assertError: 'flowchart LR
    A@{ shape: rect }'
		line: 2
		column: 6
		reason: '"@{ }" is not supported yet'.
	self
		assertError: 'flowchart LR
    A --> B
    linkStyle 0 stroke:#ff3'
		line: 3
		column: 5
		reason: '"linkStyle" is not supported yet'.
	self
		assertError: 'flowchart LR
    A --> B
    click A callback'
		line: 3
		column: 5
		reason: '"click" is not supported yet'
]

{ #category : 'tests' }
MmdFlowchartParserTest >> testWindowsLineEnds [

	self assert: (self idsOf: (self parse: 'flowchart LR' , String crlf , '    A --> B' , String crlf)) equals: #( 'A' 'B' )
]
