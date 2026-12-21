"
I test MmdClassDiagramParser. Most of my sources are the examples of Mermaid's class diagram documentation (https://mermaid.js.org/syntax/classDiagram.html), each checked against the model it should produce. The examples that use syntax not supported yet (notes, class labels, backtick names, lollipop interfaces, namespaces, styles) check that the error says so, with its line and column.
"
Class {
	#name : 'MmdClassDiagramParserTest',
	#superclass : 'TestCase',
	#category : 'Mermaid-Parser-Tests',
	#package : 'Mermaid-Parser-Tests'
}

{ #category : 'helpers' }
MmdClassDiagramParserTest >> assertError: aString line: lineInteger column: columnInteger reason: reasonString [

	| error |
	error := [
		         self parse: aString.
		         nil ]
		         on: MmdParseError
		         do: [ :each | each return: each ].
	self assert: error notNil description: 'expected an MmdParseError'.
	self assert: error line equals: lineInteger.
	self assert: error column equals: columnInteger.
	self assert: (error reason includesSubstring: reasonString)
]

{ #category : 'helpers' }
MmdClassDiagramParserTest >> classNamesOf: aDiagram [

	^ (aDiagram classes collect: [ :each | each name ]) asArray
]

{ #category : 'helpers' }
MmdClassDiagramParserTest >> headsOf: aDiagram [
	"Answer each relation as an array: left, left head, line style, right head, right."

	^ (aDiagram relations collect: [ :each |
			   {
				   each left.
				   each leftHead.
				   each lineStyle.
				   each rightHead.
				   each right } ]) asArray
]

{ #category : 'helpers' }
MmdClassDiagramParserTest >> membersOf: aClass [

	^ (aClass members collect: [ :each | each displayString ]) asArray
]

{ #category : 'helpers' }
MmdClassDiagramParserTest >> parse: aString [

	^ MmdClassDiagram parse: aString
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testAnimalExample [
	"The first example of the docs, without its notes, which are not supported yet."

	| diagram |
	diagram := self parse: '---
title: Animal example
---
classDiagram
    Animal <|-- Duck
    Animal <|-- Fish
    Animal <|-- Zebra
    Animal : +int age
    Animal : +String gender
    Animal: +isMammal()
    Animal: +mate()
    class Duck{
        +String beakColor
        +swim()
        +quack()
    }
    class Fish{
        -int sizeInFeet
        -canEat()
    }
    class Zebra{
        +bool is_wild
        +run()
    }'.
	self assert: diagram title equals: 'Animal example'.
	self assert: (self classNamesOf: diagram) equals: #( 'Animal' 'Duck' 'Fish' 'Zebra' ).
	self assert: (self membersOf: (diagram classNamed: 'Animal')) equals: #( '+int age' '+String gender' '+isMammal()' '+mate()' ).
	self assert: (self membersOf: (diagram classNamed: 'Duck')) equals: #( '+String beakColor' '+swim()' '+quack()' ).
	self assert: (self membersOf: (diagram classNamed: 'Fish')) equals: #( '-int sizeInFeet' '-canEat()' ).
	self assert: diagram relations size equals: 3.
	self assert: (diagram relations allSatisfy: [ :each | each leftHead = #inheritance and: [ each left = 'Animal' ] ])
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testAnnotationAfterClassName [

	| diagram |
	diagram := self parse: 'classDiagram
  class Shape <<interface>>'.
	self assert: (diagram classNamed: 'Shape') annotations asArray equals: #( 'interface' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testAnnotationStatement [

	| diagram shape |
	diagram := self parse: 'classDiagram
class Shape
<<interface>> Shape
Shape : noOfVertices
Shape : draw()'.
	shape := diagram classNamed: 'Shape'.
	self assert: shape annotations asArray equals: #( 'interface' ).
	self assert: (self membersOf: shape) equals: #( 'noOfVertices' 'draw()' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testAnnotationsInBodies [

	| diagram color |
	diagram := self parse: 'classDiagram
class Shape{
    <<interface>>
    noOfVertices
    draw()
}
class Color{
    <<enumeration>>
    RED
    BLUE
    GREEN
    WHITE
    BLACK
}
'.
	self assert: (diagram classNamed: 'Shape') annotations asArray equals: #( 'interface' ).
	color := diagram classNamed: 'Color'.
	self assert: color annotations asArray equals: #( 'enumeration' ).
	self assert: (self membersOf: color) equals: #( 'RED' 'BLUE' 'GREEN' 'WHITE' 'BLACK' )
]

{ #category : 'tests - unsupported' }
MmdClassDiagramParserTest >> testBacktickNamesAreNotSupportedYet [

	self
		assertError: 'classDiagram
    class `Animal Class!`'
		line: 2
		column: 11
		reason: 'backticks'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testBadDirection [

	self
		assertError: 'classDiagram
direction UP'
		line: 2
		column: 11
		reason: 'expected TB, TD, BT, LR or RL'
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testBankExampleWithMembersAfterColons [

	| diagram account |
	diagram := self parse: '---
title: Bank example
---
classDiagram
    class BankAccount
    BankAccount : +String owner
    BankAccount : +Bigdecimal balance
    BankAccount : +deposit(amount)
    BankAccount : +withdrawal(amount)
'.
	self assert: diagram title equals: 'Bank example'.
	account := diagram classNamed: 'BankAccount'.
	self assert: (account attributes collect: [ :each | each text ]) asArray equals: #( 'String owner' 'Bigdecimal balance' ).
	self assert: (account methods collect: [ :each | each name ]) asArray equals: #( 'deposit' 'withdrawal' ).
	self assert: account methods first parameters equals: 'amount'.
	self assert: account methods first visibility equals: $+
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testCardinalities [

	| diagram relations |
	diagram := self parse: 'classDiagram
    Customer "1" --> "*" Ticket
    Student "1" --> "1..*" Course
    Galaxy --> "many" Star : Contains'.
	relations := diagram relations.
	self assert: (relations collect: [ :each | each leftCardinality ]) asArray equals: #( '1' '1' nil ).
	self assert: (relations collect: [ :each | each rightCardinality ]) asArray equals: #( '*' '1..*' 'many' ).
	self assert: relations last label equals: 'Contains'.
	self assert: (self classNamesOf: diagram) equals: #( 'Customer' 'Ticket' 'Student' 'Course' 'Galaxy' 'Star' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testClassBody [

	| diagram |
	diagram := self parse: 'classDiagram
class BankAccount{
    +String owner
    +BigDecimal balance
    +deposit(amount)
    +withdrawal(amount)
}'.
	self
		assert: (self membersOf: (diagram classNamed: 'BankAccount'))
		equals: #( '+String owner' '+BigDecimal balance' '+deposit(amount)' '+withdrawal(amount)' )
]

{ #category : 'tests - unsupported' }
MmdClassDiagramParserTest >> testClassLabelsAreNotSupportedYet [

	self
		assertError: 'classDiagram
    class Animal["Animal with a label"]'
		line: 2
		column: 17
		reason: 'class labels'
]

{ #category : 'tests' }
MmdClassDiagramParserTest >> testClassNamesWithDashesAndUnderscores [

	| diagram |
	diagram := self parse: 'classDiagram
my-class --> my_other_class'.
	self assert: (self classNamesOf: diagram) equals: #( 'my-class' 'my_other_class' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testClassesDeclaredByRelations [

	| diagram |
	diagram := self parse: 'classDiagram
    class Animal
    Vehicle <|-- Car'.
	self assert: (self classNamesOf: diagram) equals: #( 'Animal' 'Vehicle' 'Car' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testComments [

	| diagram |
	diagram := self parse: 'classDiagram
%% This whole line is a comment classDiagram class Shape <<interface>>
class Shape{
    <<interface>>
    noOfVertices
    draw()
}'.
	self assert: (self classNamesOf: diagram) equals: #( 'Shape' ).
	self assert: (self membersOf: (diagram classNamed: 'Shape')) equals: #( 'noOfVertices' 'draw()' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testDirection [

	| diagram |
	diagram := self parse: 'classDiagram
  direction RL
  class Student {
    -idCard : IdCard
  }
  class IdCard{
    -id : int
    -name : string
  }
  class Bike{
    -id : int
    -name : string
  }
  Student "1" --o "1" IdCard : carries
  Student "1" --o "1" Bike : rides'.
	self assert: diagram direction equals: #RL.
	self assert: (self membersOf: (diagram classNamed: 'IdCard')) equals: #( '-id : int' '-name : string' ).
	self assert: (diagram relations collect: [ :each | each rightHead ]) asArray equals: #( #aggregation #aggregation )
]

{ #category : 'tests' }
MmdClassDiagramParserTest >> testDirectionTDMeansTB [

	self
		assert: (self parse: 'classDiagram
direction TD') direction
		equals: #TB
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testEmptyBody [

	| diagram |
	diagram := self parse: 'classDiagram
    class MyClass{
    }
    class Other {}'.
	self assert: (self classNamesOf: diagram) equals: #( 'MyClass' 'Other' ).
	self assert: (diagram classNamed: 'MyClass') members isEmpty
]

{ #category : 'tests' }
MmdClassDiagramParserTest >> testEmptyDiagram [

	| diagram |
	diagram := self parse: 'classDiagram'.
	self assert: diagram classes isEmpty.
	self assert: diagram relations isEmpty.
	self assert: diagram direction equals: #TB
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testEmptySource [

	self
		assertError: ''
		line: 1
		column: 1
		reason: 'expected "classDiagram"'
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testFrontMatterWithoutTitle [

	| diagram |
	diagram := self parse: '---
  config:
    class:
      hideEmptyMembersBox: true
---
classDiagram
  class Duck'.
	self assert: diagram title isNil.
	self assert: (self classNamesOf: diagram) equals: #( 'Duck' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testGenerics [

	| diagram square |
	diagram := self parse: 'classDiagram
class Square~Shape~{
    int id
    List~int~ position
    setPoints(List~int~ points)
    getPoints() List~int~
}

Square : -List~string~ messages
Square : +setMessages(List~string~ messages)
Square : +getMessages() List~string~
Square : +getDistanceMatrix() List~List~int~~'.
	square := diagram classNamed: 'Square'.
	self assert: square generic equals: 'Shape'.
	self assert: square displayName equals: 'Square<Shape>'.
	self
		assert: (self membersOf: square)
		equals: #( 'int id' 'List<int> position' '-List<string> messages' 'setPoints(List<int> points)' 'getPoints() : List<int>'
			   '+setMessages(List<string> messages)' '+getMessages() : List<string>' '+getDistanceMatrix() : List<List<int>>' )
]

{ #category : 'tests' }
MmdClassDiagramParserTest >> testHeaderV2AndWindowsLineEnds [

	| diagram |
	diagram := self parse: 'classDiagram-v2' , String crlf , 'A <|-- B' , String crlf.
	self assert: (self classNamesOf: diagram) equals: #( 'A' 'B' )
]

{ #category : 'tests - unsupported' }
MmdClassDiagramParserTest >> testLollipopsAreNotSupportedYet [

	self
		assertError: 'classDiagram
  bar ()-- foo'
		line: 2
		column: 7
		reason: 'lollipop'.
	self
		assertError: 'classDiagram
  Class01 --() bar'
		line: 2
		column: 13
		reason: 'lollipop'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testMissingHeader [

	self
		assertError: '
  graph TD'
		line: 2
		column: 3
		reason: 'expected "classDiagram"'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testMissingRightClass [

	self
		assertError: 'classDiagram
A <|-- '
		line: 2
		column: 8
		reason: 'expected a class name'
]

{ #category : 'tests - unsupported' }
MmdClassDiagramParserTest >> testNamespacesAreNotSupportedYet [

	self
		assertError: 'classDiagram
namespace BaseShapes {
    class Triangle
}'
		line: 2
		column: 1
		reason: '"namespace" is not supported yet'
]

{ #category : 'tests - unsupported' }
MmdClassDiagramParserTest >> testNotesAreNotSupportedYet [
	"The first example of the docs, with its notes."

	self
		assertError: '---
title: Animal example
---
classDiagram
    note "From Duck till Zebra"
    Animal <|-- Duck'
		line: 5
		column: 5
		reason: '"note" is not supported yet'
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testRelationTypes [

	| diagram |
	diagram := self parse: 'classDiagram
classA <|-- classB
classC *-- classD
classE o-- classF
classG <-- classH
classI -- classJ
classK <.. classL
classM <|.. classN
classO .. classP
'.
	self assert: (self headsOf: diagram) equals: {
			{ 'classA'. #inheritance. #solid. nil. 'classB' }.
			{ 'classC'. #composition. #solid. nil. 'classD' }.
			{ 'classE'. #aggregation. #solid. nil. 'classF' }.
			{ 'classG'. #association. #solid. nil. 'classH' }.
			{ 'classI'. nil. #solid. nil. 'classJ' }.
			{ 'classK'. #association. #dashed. nil. 'classL' }.
			{ 'classM'. #inheritance. #dashed. nil. 'classN' }.
			{ 'classO'. nil. #dashed. nil. 'classP' } }
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testRelationTypesPointingRightWithLabels [

	| diagram |
	diagram := self parse: 'classDiagram
classA --|> classB : Inheritance
classC --* classD : Composition
classE --o classF : Aggregation
classG --> classH : Association
classI -- classJ : Link(Solid)
classK ..> classL : Dependency
classM ..|> classN : Realization
classO .. classP : Link(Dashed)
'.
	self assert: (self headsOf: diagram) equals: {
			{ 'classA'. nil. #solid. #inheritance. 'classB' }.
			{ 'classC'. nil. #solid. #composition. 'classD' }.
			{ 'classE'. nil. #solid. #aggregation. 'classF' }.
			{ 'classG'. nil. #solid. #association. 'classH' }.
			{ 'classI'. nil. #solid. nil. 'classJ' }.
			{ 'classK'. nil. #dashed. #association. 'classL' }.
			{ 'classM'. nil. #dashed. #inheritance. 'classN' }.
			{ 'classO'. nil. #dashed. nil. 'classP' } }.
	self
		assert: (diagram relations collect: [ :each | each label ]) asArray
		equals: #( 'Inheritance' 'Composition' 'Aggregation' 'Association' 'Link(Solid)' 'Dependency' 'Realization' 'Link(Dashed)' )
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testReturnTypes [

	| diagram methods |
	diagram := self parse: 'classDiagram
class BankAccount{
    +String owner
    +BigDecimal balance
    +deposit(amount) bool
    +withdrawal(amount) int
}'.
	methods := (diagram classNamed: 'BankAccount') methods.
	self assert: (methods collect: [ :each | each returnType ]) asArray equals: #( 'bool' 'int' ).
	self assert: methods first displayString equals: '+deposit(amount) : bool'
]

{ #category : 'tests' }
MmdClassDiagramParserTest >> testStaticAndAbstractMembers [

	| diagram members |
	diagram := self parse: 'classDiagram
class Shape{
    someAbstractMethod()*
    someStaticMethod()$
    String someField$
    someAbstractMethod2() int*
}'.
	members := (diagram classNamed: 'Shape') members.
	self assert: (members collect: [ :each | each classifier ]) asArray equals: #( #static #abstract #static #abstract ).
	self
		assert: (members collect: [ :each | each displayString ]) asArray
		equals: #( 'String someField' 'someAbstractMethod()' 'someStaticMethod()' 'someAbstractMethod2() : int' )
]

{ #category : 'tests - unsupported' }
MmdClassDiagramParserTest >> testStylesAreNotSupportedYet [

	self
		assertError: 'classDiagram
    class Animal:::someclass'
		line: 2
		column: 17
		reason: 'styles'.
	self
		assertError: 'classDiagram
  class Animal
  style Animal fill:#f9f'
		line: 3
		column: 3
		reason: '"style" is not supported yet'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testTextAfterStatement [

	self
		assertError: 'classDiagram
class A B'
		line: 2
		column: 9
		reason: 'unexpected "B"'
]

{ #category : 'tests - docs' }
MmdClassDiagramParserTest >> testTwoWayRelation [

	| diagram |
	diagram := self parse: 'classDiagram
    Animal <|--|> Zebra'.
	self assert: (self headsOf: diagram) equals: { { 'Animal'. #inheritance. #solid. #inheritance. 'Zebra' } }
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testUnclosedAnnotation [

	self
		assertError: 'classDiagram
<<interface Shape'
		line: 2
		column: 1
		reason: 'not closed with ">>"'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testUnclosedBody [

	self
		assertError: 'classDiagram
class Duck{
    +swim()'
		line: 2
		column: 11
		reason: 'not closed with "}"'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testUnclosedFrontMatter [

	self
		assertError: '---
title: x
classDiagram'
		line: 1
		column: 1
		reason: 'front matter is not closed'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testUnclosedQuote [

	self
		assertError: 'classDiagram
A "1 --> B'
		line: 2
		column: 3
		reason: 'quoted text is not closed'
]

{ #category : 'tests - errors' }
MmdClassDiagramParserTest >> testUnknownRelation [

	self
		assertError: 'classDiagram
  A -x B'
		line: 2
		column: 5
		reason: 'expected ":" or a relation'
]
