# Viva Guide: Interactive Binary Tree and BST Visualizer

Read this together with the code. Run the program, try every button, then read each method once while the
animation is playing. Examiners can tell quickly whether you understand your own code.

---

## 1. Your 60-second introduction

"My project is an interactive Java Swing application that visualizes Binary Trees and Binary Search Trees.
The data structures are implemented manually with a `TreeNode` class, `BinaryTree` and `BinarySearchTree`; I did not use
TreeSet or TreeMap. Each operation (insert, search, delete, four traversals, min, max) is animated: the algorithm
produces a list of steps, and the canvas plays them one by one, highlighting the current node, the path, and
the node being deleted. A statistics panel shows nodes, height, leaves, internal nodes, and the time and space complexity
of the selected operation. The model code has no GUI code, so it is easy to test and explain."

---

## 2. Architecture in one picture

```
Button click -> TreeController -> asks model for animation Steps (tree NOT changed yet)
                               -> AnimationPlayer plays Steps on TreeCanvas (Swing Timer)
                               -> when finished: model really changes the tree
                               -> canvas.refresh() (nodes slide to new places) + stats update
```

| Class | Job |
|---|---|
| `TreeNode` | one node: `data`, `left`, `right` |
| `BinaryTree` | level-order insert, search, delete, 4 traversals, height, counts |
| `BinarySearchTree` | extends BinaryTree; BST insert, search, delete (3 cases), min, max |
| `Step`, `StepType` | one animation frame: node + colour type + message |
| `AnimationPlayer` | plays steps using `javax.swing.Timer` |
| `TreeController` | validates input, connects UI and model |
| `TreeCanvas` | layout, drawing, smooth movement, highlights |
| `ControlPanel`, `TraversalPanel`, `StatsPanel` | the three panels |
| `TreeWorkspacePanel` | one screen; reused for Binary Tree and BST |
| `MainFrame`, `DashboardPanel` | window, sidebar, CardLayout, home page |
| `Theme`, `Complexity` | colours/fonts; complexity text per operation |

**Why BST extends BinaryTree:** a BST *is a* binary tree with one extra rule. Traversals, height and counts are
inherited unchanged; only insert, search and delete are overridden (polymorphism).

---

## 3. Binary Tree vs Binary Search Tree

| Aspect | Binary Tree | Binary Search Tree |
|---|---|---|
| Definition | Each node has at most 2 children | Binary tree + ordering rule |
| Ordering | None | left subtree < node < right subtree |
| Insert (this project) | First vacant slot in level order, O(n) | Compare and go left/right, O(h) |
| Search | Must check nodes one by one, O(n) | Discard one half each step, O(h) |
| Delete | Copy deepest node's value, remove deepest leaf | 3 cases: leaf, one child, two children |
| Inorder output | Arbitrary | **Always sorted** |
| Duplicates | Allowed | Not allowed (this project) |
| Shape | Compact (level-order fill) | Depends on insertion order, can become skewed |

---

## 4. Every operation explained

Sample BST used below: insert `50, 30, 70, 20, 40, 60, 80`

```
          50
        /    \
      30      70
     /  \    /  \
   20   40  60   80
```

### 4.1 Binary Tree operations

**Insert (level order).** Use a queue. Take a node from the queue; if its left slot is empty, put the new node there;
else if its right slot is empty, put it there; otherwise add both children to the queue and continue.
Example: inserting 1..7 builds a perfect tree row by row. Time O(n), space O(n) (queue).

**Search.** Recursive preorder: check the node, then the left subtree, then the right subtree. No ordering means no
shortcut. Time O(n), space O(h) recursion.

**Delete.** Removing a node directly could disconnect the tree. So: (1) find the node, (2) find the deepest, right-most node
(the last one in level order; it is always a leaf), (3) copy that value into the node to delete, (4) remove the deepest leaf.
Time O(n).

**Traversals** (n nodes, each visited once, time O(n)):

| Traversal | Order | Result for the sample 1..7 binary tree |
|---|---|---|
| Preorder | Root, Left, Right | 1 2 4 5 3 6 7 |
| Inorder | Left, Root, Right | 4 2 5 1 6 3 7 |
| Postorder | Left, Right, Root | 4 5 2 6 7 3 1 |
| Level order | level by level (queue) | 1 2 3 4 5 6 7 |

**Height** = 1 + max(height(left), height(right)); empty tree = 0. **Nodes** = 1 + nodes(left) + nodes(right).
**Leaf** = no children. **Internal** = nodes - leaves.

### 4.2 BST operations

**Insert.** Compare with the node: smaller goes left, larger goes right, repeat until an empty spot (`null`) is found.
Example: insert 65 -> 50 (65 > 50, right) -> 70 (65 < 70, left) -> 60 (65 > 60, right) -> empty, insert. Time O(h).

**Search.** Same path as insert. Equal = found; smaller = go left only; larger = go right only. Searching 60 takes 3
comparisons (50, 70, 60) instead of checking all 7 nodes.

**Delete: three cases** (animated in the project):
1. **Leaf**: just remove it. Delete 20: the parent's left becomes `null`.
2. **One child**: the child takes its place. If 60 has only child 65, then 70's left becomes 65.
3. **Two children**: replace the node's value with its **inorder successor** (the smallest value in the right
   subtree), then delete that successor from the right subtree. Delete 50: successor is 60 (go right to 70, then
   left to 60), so 60 becomes the root and the old 60 node is removed (it is a leaf or has one child, cases 1/2).
   *Why the successor?* It is the next larger value, so it keeps `left < node < right` true. The inorder predecessor
   (largest value in the left subtree) works equally well.

**Minimum:** keep going left. **Maximum:** keep going right. Time O(h).

**BST traversals on the sample tree:**

| Traversal | Output |
|---|---|
| Preorder | 50 30 20 40 70 60 80 |
| Inorder | 20 30 40 50 60 70 80 (sorted) |
| Postorder | 20 40 30 60 80 70 50 |
| Level order | 50 30 70 20 40 60 80 |

---

## 5. Key code snippets (from the project)

**BST insert (recursive)**
```java
private TreeNode insertRecursive(TreeNode node, TreeNode newNode) {
    if (node == null) return newNode;                       // empty spot found
    if (newNode.data < node.data) node.left  = insertRecursive(node.left,  newNode);
    else                          node.right = insertRecursive(node.right, newNode);
    return node;                                            // re-link this node to its parent
}
```
Line-by-line: the base case is an empty spot; otherwise we recurse into one subtree and assign the returned subtree
root back, which is how the new node gets attached.

**BST search**
```java
private TreeNode searchRecursive(TreeNode node, int value) {
    if (node == null || node.data == value) return node;   // not found (null) or found
    if (value < node.data) return searchRecursive(node.left, value);
    return searchRecursive(node.right, value);
}
```

**BST delete (3 cases)**
```java
private TreeNode deleteRecursive(TreeNode node, int value) {
    if (node == null) return null;
    if (value < node.data)      node.left  = deleteRecursive(node.left,  value);
    else if (value > node.data) node.right = deleteRecursive(node.right, value);
    else {                                                   // node found
        if (node.left  == null) return node.right;           // leaf or only right child
        if (node.right == null) return node.left;            // only left child
        TreeNode successor = minNode(node.right);            // two children
        node.data  = successor.data;
        node.right = deleteRecursive(node.right, successor.data);
    }
    return node;
}
```

**Inorder traversal**
```java
private void inorder(TreeNode node, List<TreeNode> result) {
    if (node == null) return;        // base case
    inorder(node.left, result);      // 1. everything on the left
    result.add(node);                // 2. the node itself
    inorder(node.right, result);     // 3. everything on the right
}
```

**Height**
```java
private int height(TreeNode node) {
    if (node == null) return 0;
    return 1 + Math.max(height(node.left), height(node.right));
}
```

**Level-order (queue, not recursion)**
```java
Queue<TreeNode> queue = new LinkedList<>();
queue.add(root);
while (!queue.isEmpty()) {
    TreeNode current = queue.poll();
    result.add(current);
    if (current.left  != null) queue.add(current.left);
    if (current.right != null) queue.add(current.right);
}
```

**How the animation works:** `traceSearch(value)` returns `List<Step>`; each `Step` = (node, StepType, message).
`AnimationPlayer` runs a `javax.swing.Timer`; every tick it calls `canvas.applyStep(step)`, which colours the node.
For insert/delete the tree is changed only *after* the last step, so you see the path first and then the update.

**How the layout works (inorder-index method):** x = inorder position x spacing, y = depth x spacing.
Every node has a different inorder position, so no two nodes overlap, and a node always lies between its left and right
subtrees. Nodes move to their new positions smoothly with a 16 ms timer (easing).

---

## 6. Time and space complexity

h = height, n = number of nodes, w = widest level.

| Operation | Binary Tree | BST |
|---|---|---|
| Insert | O(n) time, O(n) space (queue) | O(h) time (avg O(log n), worst O(n)), O(h) space |
| Search | O(n), O(h) | O(h), O(h) |
| Delete | O(n), O(n) | O(h), O(h) |
| Min / Max | - | O(h) time, O(h) recursive (O(1) with a loop) |
| Preorder / Inorder / Postorder | O(n) time, O(h) space | same |
| Level order | O(n) time, O(w) space (up to O(n)) | same |
| Height / counts | O(n), O(h) | same |

h ranges from log2(n) (balanced) to n (skewed). Insert 10, 20, 30, 40 ... in sorted order and the BST becomes a line (worst case).
Fixing that needs a self-balancing tree (AVL or Red-Black), which is outside this project's scope.

---

## 7. Recursion explained

Recursion = a method calls itself on a smaller problem. Every recursive method needs a **base case** (stops the calls)
and a **recursive case** (moves toward the base case). For trees the base case is `node == null`, and the smaller problem is a subtree.

**Call-stack walkthrough: inorder on `50 -> (30, 70)`**
```
inorder(50)
  inorder(30)
    inorder(null)      returns
    visit 30           OUTPUT: 30
    inorder(null)      returns
  visit 50             OUTPUT: 50
  inorder(70)
    inorder(null)      returns
    visit 70           OUTPUT: 70
    inorder(null)      returns
Output: 30 50 70
```
The stack never holds more than h frames, which is why DFS traversals use O(h) space.

**Why recursion fits trees:** a tree is a recursive structure (every subtree is itself a tree), so the code mirrors the
definition. **Where I did not use recursion:** level-order traversal, because it needs a queue (breadth first).

---

## 8. Likely viva questions and model answers

1. **What is a binary tree?** A tree in which every node has at most two children, called left and right.
2. **What is a BST?** A binary tree in which, for every node, all values in the left subtree are smaller and all values in the right subtree are larger.
3. **Difference between binary tree and BST?** Section 3: the BST has the ordering property, which makes search O(h), and its inorder traversal is sorted.
4. **Which traversal gives sorted output for a BST? Why?** Inorder, because it visits left (smaller), node, right (larger) at every node.
5. **Define preorder, inorder, postorder.** Root-Left-Right, Left-Root-Right, Left-Right-Root.
6. **Which traversal uses a queue?** Level order (BFS). The others are DFS and use the call stack.
7. **Which traversal is used to copy a tree? To delete a tree?** Preorder to copy (parent before children); postorder to delete (children before parent).
8. **How did you insert into the plain binary tree?** First empty slot in level order, found with a queue.
9. **Why is search O(n) in a binary tree but O(h) in a BST?** No ordering means any node could hold the value; the BST ordering lets us discard one subtree per comparison.
10. **Best and worst case of BST search?** Best O(1) (root), average O(log n), worst O(n) for a skewed tree.
11. **When does a BST become skewed?** When values are inserted in sorted (or reverse sorted) order.
12. **How do you fix a skewed BST?** Use a self-balancing tree such as AVL or Red-Black (not implemented here).
13. **Explain BST deletion.** Three cases: leaf (remove), one child (replace with the child), two children (replace with inorder successor, then delete the successor).
14. **What is the inorder successor?** The next larger value: the smallest node in the right subtree.
15. **Can you use the predecessor instead?** Yes, the largest node in the left subtree, and the BST property is still preserved.
16. **Why is the successor never a node with two children?** It is the left-most node of the right subtree, so it has no left child: it is a leaf or has only a right child (cases 1 or 2).
17. **How did you delete from the general binary tree?** Replace the node's value with the deepest, right-most node's value, then remove that leaf.
18. **How do you find the minimum and maximum in a BST?** Follow left pointers until null for the minimum; follow right pointers for the maximum.
19. **How do you calculate the height?** `1 + max(height(left), height(right))`, base case 0 for null. I count in nodes; counting edges gives one less.
20. **How do you count leaf and internal nodes?** Leaf: both children null. Internal = total nodes - leaves.
21. **Maximum nodes at level L / in a tree of height h?** 2^L at level L (root is level 0); 2^h - 1 in a tree of height h (counted in nodes).
22. **What happens with duplicates?** My BST rejects them (message shown). A plain binary tree accepts them.
23. **What is recursion and what are its parts?** A method calling itself; needs a base case and a recursive case.
24. **What is the space complexity of recursive traversal?** O(h) for the call stack: O(log n) balanced, O(n) skewed.
25. **Why did you not use TreeSet/TreeMap?** The aim is to implement and understand the data structure itself; those classes hide the logic (they are Red-Black trees).
26. **Why separate the model from the GUI?** So the algorithms can be tested and explained without Swing, and the same model can drive different displays.
27. **How does the animation work?** The model returns Steps; a Swing Timer plays them one by one; the tree is changed only after the last step.
28. **Why a Swing Timer and not Thread.sleep?** Swing is single threaded: sleeping on the event thread would freeze the window. A Timer fires on the event thread without blocking it.
29. **How do you avoid overlapping nodes when drawing?** Inorder-index layout: each node gets a unique x from its inorder position, and y from its depth.
30. **What is the difference between a complete, full and perfect binary tree?** Full: every node has 0 or 2 children. Complete: all levels filled except possibly the last, which is filled left to right (what level-order insertion creates). Perfect: all levels completely filled.
31. **What are real-world uses?** Expression trees, heaps (complete binary trees), BST/B-tree style database indexes, file systems, decision trees, autocomplete.
32. **Can a BST be built from preorder alone? A binary tree from inorder alone?** A BST can (insert in preorder order). A general binary tree cannot be rebuilt from inorder alone; it needs two traversals such as inorder + preorder.
33. **What is the difference between `search` here and Java's `contains`?** Mine is a hand-written recursive search that returns the node (so it can be highlighted); the built-in collections hide the implementation.
34. **What if the examiner asks for a modification live?** Typical ones: add a "count nodes at level k" method, a "mirror tree" method, or "is this tree a BST?". All are short recursive methods on `TreeNode`; for example mirror = swap `left` and `right` at every node recursively.

---

## 9. Demonstration script (about 6 to 7 minutes)

| Time | Action | What to say |
|---|---|---|
| 0:00 | Show the **Dashboard** | "This is my visualizer: two trees, an animated canvas, and an information panel. The colour guide explains the highlights." |
| 0:30 | Open **Binary Tree**, press **Build Tree** (1,2,3,4,5,6,7) | "A binary tree has no ordering, so values fill level by level, found with a queue." |
| 1:00 | Click **Preorder**, **Inorder**, **Postorder**, **Level-order** | "The numbered badges show the visiting order; the output box lists it. Preorder is Root-Left-Right..." |
| 2:00 | Search 6, then **Delete** 2 | "Search must check nodes one after another, O(n). Delete copies the deepest node's value into the deleted position, then removes that leaf." |
| 2:45 | Open **BST**, **Build Tree** (50, 30, 70, 20, 40, 60, 80) | "Now the ordering rule: smaller to the left, larger to the right." |
| 3:15 | **Search** 60, then 65 | "60 takes three comparisons because a whole half is skipped each time. 65 reaches an empty spot, so it does not exist. Look at the complexity: O(h)." |
| 4:00 | **Insert** 65 | "The yellow path shows where it goes; the green node is the new one." Try inserting 40 again to show the duplicate message. |
| 4:30 | **Delete** 20 (leaf); then 60 (one child, 65); then 50 (two children) | "Red is the node being deleted. In case 3 orange is the inorder successor, which replaces it." |
| 5:30 | **Inorder** traversal, **Find Min**, **Find Max** | "Inorder is sorted: that is the BST property." |
| 6:00 | **Reset Tree**, build `10,20,30,40,50,60,70` | "Sorted input gives a skewed tree: height 7, and search becomes O(n). That is why balanced trees such as AVL exist." |
| 6:30 | Show the code: `deleteRecursive` and `inorder` | Walk through the three delete cases and the base case. |

Suggested order to *delete* in the live demo (so that every case appears): build `50, 30, 70, 20, 40, 60, 80`,
insert `65`, delete `20` (leaf), delete `60` (one child), delete `50` (two children).

---

## 10. Be ready to explain honestly

- Height is counted in **nodes** in this project. If your syllabus counts edges, say "subtract one".
- A plain binary tree has no standard "insert" (there is no ordering), so I chose level-order insertion; mention this when asked.
- The BST is not self-balancing, so the worst case is O(n).
- The tree size is limited to 31 nodes in the demo only so the drawing stays readable; the data structure itself has no limit.
