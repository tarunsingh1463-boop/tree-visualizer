# Interactive Binary Tree and Binary Search Tree Visualizer

A Java Swing desktop application that teaches Binary Trees and Binary Search Trees
through animated, real-time operations. No external libraries or frameworks.

## Requirements
- JDK 17 or newer (tested with JDK 21)
- VS Code with the **Extension Pack for Java** (or any terminal)

## How to run

### In VS Code
1. `File > Open Folder...` and choose the `TreeVisualizer` folder.
2. Open `src/Main.java` and click **Run** above `public static void main`.

### From a terminal
- Windows: double-click `run.bat`
- Linux / macOS: `./run.sh`
- Manual:
  ```
  javac -encoding UTF-8 -d bin src/Main.java src/*/*.java
  java -cp bin Main
  ```

### Console tests for the data structures (no GUI)
```
java -cp bin test.ModelTest
```
Expected last line: `Passed: 57   Failed: 0`

## Features
**Binary Tree:** build from list, insert (level order), search, delete (deepest-node method),
preorder / inorder / postorder / level-order traversal, height, total / leaf / internal node counts.

**Binary Search Tree:** insert, search, delete (leaf, one child, two children), minimum, maximum,
all traversals, duplicate rejection, statistics after every operation.

**Visualization:** circles and lines, animated insertion / search path, highlighted current node,
numbered traversal badges, red node + orange replacement during deletion, smooth movement of
nodes when the tree changes, status message for every step, adjustable animation speed.

**Information panel:** total nodes, height, leaves, internal nodes, traversal output,
and the time / space complexity of the selected operation.

## Folder structure
```
src/
  Main.java                    entry point
  model/                       pure data-structure code (no Swing)
    TreeNode.java              one node: data, left, right
    BinaryTree.java            general binary tree
    BinarySearchTree.java      BST (extends BinaryTree)
  animation/
    Step.java, StepType.java   one animation frame
    AnimationPlayer.java       plays steps with a Swing Timer
  controller/
    TreeController.java        connects buttons -> model -> canvas
  ui/                          all Swing screens and widgets
  util/                        Theme (colours, fonts), Complexity (time/space text)
  test/ModelTest.java          console tests
VIVA_GUIDE.md                  viva preparation notes
```

## Design notes
- Height is counted in **nodes** (empty tree = 0, single node = 1). For the "edges" convention subtract 1.
- A BST rejects duplicates. A plain binary tree allows them.
- Values must be integers between -9999 and 9999; the demo is limited to 31 nodes so the drawing stays readable.
- The model classes never draw. They return a list of `Step` objects and the canvas plays them.
