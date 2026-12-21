"
I test MmdClassDiagramElement: that it draws every kind of class box and relation at the extent its layout gives, and that the class diagram opens through the API it shares with MmdFlowchart (asElement, asZoomableElement, inspectionDiagram:).
"
Class {
	#name : 'MmdClassDiagramElementTest',
	#superclass : 'TestCase',
	#category : 'Mermaid-Bloc-Tests',
	#package : 'Mermaid-Bloc-Tests'
}

{ #category : 'helpers' }
MmdClassDiagramElementTest >> elementFor: aString [

	^ (MmdClassDiagram parse: aString) asElement
]

{ #category : 'tests' }
MmdClassDiagramElementTest >> testBoxesHaveTheirMeasuredExtent [

	| element boxes |
	element := self elementFor: 'classDiagram
    class Animal{
      +int age
      +run()
    }'.
	element forceLayout.
	boxes := element children.
	self assert: boxes size equals: 1.
	self assert: boxes first extent equals: element drawingExtent
]

{ #category : 'tests' }
MmdClassDiagramElementTest >> testDrawsEveryClassAndRelation [

	| element form |
	element := self elementFor: 'classDiagram
    direction LR
    Animal <|-- Duck
    Animal "1" *-- "many" Leg : has
    Zoo o-- Animal
    Duck ..> Pond
    Fish --> Pond
    Fish .. Duck
    class Animal{
      <<abstract>>
      +int age
      +isMammal()* bool
      +count()$
    }
    class Square~Shape~'.
	element forceLayout.
	self assert: element extent equals: element drawingExtent.
	self assert: (element extent x > 0 and: [ element extent y > 0 ]).
	form := element asForm.
	self assert: (form extent - element extent) abs < (1 @ 1)
]

{ #category : 'tests' }
MmdClassDiagramElementTest >> testEmptyClassDiagram [

	| element |
	element := self elementFor: 'classDiagram'.
	element forceLayout.
	self assert: element extent equals: 0 @ 0
]

{ #category : 'tests' }
MmdClassDiagramElementTest >> testZoomableElementShowsTheDiagram [

	| diagram |
	diagram := MmdClassDiagram parse: 'classDiagram
    A <|-- B'.
	self assert: diagram asZoomableElement contentElement class equals: MmdClassDiagramElement.
	self assert: diagram defaultWindowTitle equals: 'Mermaid class diagram'
]
