---
title: "107. 二叉树的层序遍历"
categories: ["算法题解"]
tags: ["树"]
leetcode: 107
difficulty: "★★☆☆☆"
source: "https://leetcode-cn.com/problems/binary-tree-level-order-traversal-ii/"
---

# 问题107 二叉树的层序遍历 ★★☆☆☆
https://leetcode-cn.com/problems/binary-tree-level-order-traversal-ii/

额， 这个就在层序遍历的结果上加一个reverse就可以了，我觉得这道题比较多余。

```java
	public List<List<Integer>> levelOrderBottom(TreeNode root) {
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

		Collections.reverse(ret);

		return ret;
	}
```

[在 LeetCode 查看](https://leetcode-cn.com/problems/binary-tree-level-order-traversal-ii/)
