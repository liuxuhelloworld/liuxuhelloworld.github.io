---
title: "704. 二分查找"
categories: ["算法题解"]
tags: ["二分查找"]
leetcode: 704
difficulty: "☆☆☆☆☆"
source: "https://leetcode-cn.com/problems/binary-search/"
---

# 问题704 二分查找 ☆☆☆☆☆
https://leetcode-cn.com/problems/binary-search/

```java
	public int search(int[] nums, int target) {
		assert nums.length > 0;

		int left = 0, right = nums.length - 1;

		while (left <= right) {
			int mid = left + (right - left) / 2;
			if (nums[mid] == target) {
				return mid;
			} else if (nums[mid] > target) {
				right = mid - 1;
			} else {
				left = mid + 1;
			}
		}

		return -1;
	}
```

[在 LeetCode 查看](https://leetcode-cn.com/problems/binary-search/)
