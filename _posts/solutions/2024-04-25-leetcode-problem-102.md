---
title: "102. 二叉树的层序遍历"
categories: ["算法题解"]
tags: ["树"]
leetcode: 102
difficulty: "★★☆☆☆"
source: "https://leetcode-cn.com/problems/binary-tree-level-order-traversal/"
---

# 问题102 二叉树的层序遍历 ★★☆☆☆
https://leetcode-cn.com/problems/binary-tree-level-order-traversal/

这个题目就是层序遍历，不赘述。

```java
	public List<List<Integer>> levelOrder(TreeNode root) {
		if (root == null) {
			return Collections.emptyList();
		}

		List<List<Integer>> ret = new ArrayList<>();

		Queue<TreeNode> queue = new LinkedList<>();
		queue.add(root);

		while (!queue.isEmpty()) {
			int size = queue.size();

			List<Integer> curLevel = new ArrayList<>(size);
			while (size-- > 0) {
				TreeNode cur = queue.poll();
				curLevel.add(cur.val);

				if (cur.left != null) {
					queue.add(cur.left);
				}
				if (cur.right != null) {
					queue.add(cur.right);
				}
			}

			ret.add(curLevel);
		}

		return ret;
	}
```

[在 LeetCode 查看](https://leetcode-cn.com/problems/binary-tree-level-order-traversal/)
