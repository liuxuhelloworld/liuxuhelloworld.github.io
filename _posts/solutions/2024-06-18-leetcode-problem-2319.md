---
title: "2319. 判断矩阵是否是一个X矩阵"
categories: ["算法题解"]
tags: ["其他"]
leetcode: 2319
difficulty: "☆☆☆☆☆"
source: "https://leetcode.cn/problems/check-if-matrix-is-x-matrix/"
---

# 问题2319 判断矩阵是否是一个X矩阵 ☆☆☆☆☆
https://leetcode.cn/problems/check-if-matrix-is-x-matrix/

这个题目比较简单了，稍微归纳一下，可以发现，对角线元素就是那些i == j或者i+j == n-1的元素，由此双循环遍历并判断即可。

```java
	public boolean checkXMatrix(int[][] grid) {
		int n = grid.length;

		for (int i = 0; i < n; i++) {
			for (int j = 0; j < n; j++) {
				if (i == j || i+j == n-1) {
					if (grid[i][j] == 0) {
						return false;
					}
				} else {
					if (grid[i][j] != 0) {
						return false;
					}
				}
			}
		}

		return true;
	}
```

[在 LeetCode 查看](https://leetcode.cn/problems/check-if-matrix-is-x-matrix/)
