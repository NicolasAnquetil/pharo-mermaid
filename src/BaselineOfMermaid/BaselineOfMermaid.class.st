"
I load Mermaid: a model of Mermaid diagrams (class diagrams and flowcharts), their parser, and a Bloc view of flowcharts.

```
Metacello new
	baseline: 'Mermaid';
	repository: 'github://<owner>/<repository>:<branch>/src';
	load.
```

Groups:
- Core: the model and the parser, with no graphics.
- BlocView: the Bloc view of flowcharts, which loads Bloc from its dev branch.
- CoreTests: the tests of the model and the parser.
- Tests: the tests of all the packages.
- default: everything.
"
Class {
	#name : 'BaselineOfMermaid',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfMermaid',
	#package : 'BaselineOfMermaid'
}

{ #category : 'baselines' }
BaselineOfMermaid >> baseline: spec [
	"The view group cannot be called Bloc: Metacello mixes it up with the Bloc dependency. Mermaid-Bloc needs Mermaid-Parser for MmdFlowchart class >> #parse:, defined there."

	<baseline>
	spec for: #common do: [
			self bloc: spec.
			spec
				package: 'Mermaid-Model';
				package: 'Mermaid-Model-Tests' with: [ spec requires: #( 'Mermaid-Model' ) ];
				package: 'Mermaid-Parser' with: [ spec requires: #( 'Mermaid-Model' ) ];
				package: 'Mermaid-Parser-Tests' with: [ spec requires: #( 'Mermaid-Parser' ) ];
				package: 'Mermaid-Bloc' with: [ spec requires: #( 'Mermaid-Parser' 'Bloc' ) ];
				package: 'Mermaid-Bloc-Tests' with: [ spec requires: #( 'Mermaid-Bloc' ) ].
			spec
				group: 'Core' with: #( 'Mermaid-Model' 'Mermaid-Parser' );
				group: 'BlocView' with: #( 'Mermaid-Bloc' );
				group: 'CoreTests' with: #( 'Mermaid-Model-Tests' 'Mermaid-Parser-Tests' );
				group: 'Tests' with: #( 'CoreTests' 'Mermaid-Bloc-Tests' );
				group: 'default' with: #( 'Core' 'BlocView' 'Tests' ) ]
]

{ #category : 'dependencies' }
BaselineOfMermaid >> bloc: spec [
	"The dev branch: BlZoomAndPanElement (Bloc-ZoomAndPan) is in no release of Bloc yet, v3.2.0 included."

	spec baseline: 'Bloc' with: [ spec repository: 'github://pharo-graphics/Bloc:dev/src' ]
]
