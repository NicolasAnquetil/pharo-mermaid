Extension { #name : 'MmdDiagram' }

{ #category : '*Mermaid-Bloc' }
MmdDiagram >> asElement [
	"Answer the MmdDiagramElement that draws me."

	^ self subclassResponsibility
]

{ #category : '*Mermaid-Bloc' }
MmdDiagram >> asZoomableElement [
	"Answer a Bloc element that draws me and that the user can zoom with the wheel and pan by dragging."

	^ BlZoomAndPanElement new
		  background: Color white;
		  constraintsDo: [ :layoutConstraints |
			  layoutConstraints horizontal matchParent.
			  layoutConstraints vertical matchParent ];
		  fitInsets: (BlInsets all: 20);
		  contentElement: self asElement;
		  yourself
]

{ #category : '*Mermaid-Bloc' }
MmdDiagram >> defaultWindowTitle [
	"Answer the title of my window when my front matter gives none."

	^ self subclassResponsibility
]

{ #category : '*Mermaid-Bloc' }
MmdDiagram >> inspectionDiagram: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Diagram'>
	^ (aBuilder instantiate: SpBlocPresenter)
		  blocElement: self asZoomableElement;
		  yourself
]

{ #category : '*Mermaid-Bloc' }
MmdDiagram >> openInSpace [
	"Open me in a window, where I can be zoomed and panned."

	| element space |
	element := self asZoomableElement.
	space := BlSpace new.
	space title: (title ifNil: [ self defaultWindowTitle ]).
	space extent: ((element contentElement drawingExtent + 40 max: 300 @ 200) min: 1200 @ 900).
	space root addChild: element.
	space show.
	^ space
]
