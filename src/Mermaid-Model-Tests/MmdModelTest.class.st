"
I test the model of Mermaid class diagrams without the parser: how classes and members are displayed, generics in angle brackets, and how a diagram collects its classes.
"
Class {
	#name : 'MmdModelTest',
	#superclass : 'TestCase',
	#category : 'Mermaid-Model-Tests',
	#package : 'Mermaid-Model-Tests'
}

{ #category : 'tests' }
MmdModelTest >> testAttributeDisplayString [

	| attribute |
	attribute := MmdAttribute new
		             visibility: $-;
		             text: 'List~string~ messages';
		             yourself.
	self assert: attribute displayString equals: '-List<string> messages'.
	self deny: attribute isMethod
]

{ #category : 'tests' }
MmdModelTest >> testClassAnnotationsAreNotRepeated [

	| class |
	class := MmdClass named: 'Shape'.
	class
		addAnnotation: 'interface';
		addAnnotation: 'interface'.
	self assert: class annotations asArray equals: #( 'interface' )
]

{ #category : 'tests' }
MmdModelTest >> testClassDisplayName [

	| class |
	class := MmdClass named: 'Square'.
	self assert: class displayName equals: 'Square'.
	class generic: 'List~int~'.
	self assert: class displayName equals: 'Square<List<int>>'
]

{ #category : 'tests' }
MmdModelTest >> testClassKeepsAttributesBeforeMethods [

	| class |
	class := MmdClass named: 'Shape'.
	class addMember: (MmdMethod new
			 name: 'draw';
			 parameters: '';
			 yourself).
	class addMember: (MmdAttribute new text: 'noOfVertices').
	self assert: (class members collect: [ :each | each displayString ]) asArray equals: #( 'noOfVertices' 'draw()' )
]

{ #category : 'tests' }
MmdModelTest >> testClassifiers [

	| member |
	member := MmdAttribute new text: 'x'.
	self deny: member isStatic.
	self deny: member isAbstract.
	member classifier: #static.
	self assert: member isStatic.
	member classifier: #abstract.
	self assert: member isAbstract
]

{ #category : 'tests' }
MmdModelTest >> testDiagramDefaults [

	| diagram |
	diagram := MmdClassDiagram new.
	self assert: diagram direction equals: #TB.
	self assert: diagram classes isEmpty.
	self assert: diagram relations isEmpty.
	self assert: diagram title isNil
]

{ #category : 'tests' }
MmdModelTest >> testDiagramEnsuresEachClassOnce [

	| diagram class |
	diagram := MmdClassDiagram new.
	class := diagram ensureClassNamed: 'Animal'.
	diagram ensureClassNamed: 'Duck'.
	self assert: (diagram ensureClassNamed: 'Animal') identicalTo: class.
	self assert: (diagram classes collect: [ :each | each name ]) asArray equals: #( 'Animal' 'Duck' )
]

{ #category : 'tests' }
MmdModelTest >> testGenericsBecomeAngleBrackets [

	self assert: (MmdGenerics toAngleBrackets: 'List~int~') equals: 'List<int>'.
	self assert: (MmdGenerics toAngleBrackets: 'List~int~ position') equals: 'List<int> position'.
	self assert: (MmdGenerics toAngleBrackets: 'Map~K, V~') equals: 'Map<K, V>'
]

{ #category : 'tests' }
MmdModelTest >> testMethodDisplayString [

	| method |
	method := MmdMethod new
		          visibility: $+;
		          name: 'getPoints';
		          parameters: 'List~int~ from';
		          returnType: 'List~int~';
		          yourself.
	self assert: method displayString equals: '+getPoints(List<int> from) : List<int>'.
	self assert: method isMethod
]

{ #category : 'tests' }
MmdModelTest >> testMethodWithoutReturnTypeOrVisibility [

	| method |
	method := MmdMethod new
		          name: 'draw';
		          parameters: '';
		          yourself.
	self assert: method displayString equals: 'draw()'
]

{ #category : 'tests' }
MmdModelTest >> testNestedGenericsBecomeAngleBrackets [

	self assert: (MmdGenerics toAngleBrackets: 'List~List~int~~') equals: 'List<List<int>>'
]

{ #category : 'tests' }
MmdModelTest >> testTextWithoutGenericsIsKept [

	self assert: (MmdGenerics toAngleBrackets: 'int age') equals: 'int age'.
	self assert: (MmdGenerics toAngleBrackets: '') equals: ''.
	self assert: (MmdGenerics toAngleBrackets: 'a ~ b') equals: 'a ~ b'
]
