---
title: "136. 只出现一次的数字"
categories: ["算法题解"]
tags: ["位操作"]
leetcode: 136
difficulty: "★☆☆☆☆"
source: "https://leetcode-cn.com/problems/single-number/"
---

# 问题136 只出现一次的数字 ★☆☆☆☆
https://leetcode-cn.com/problems/single-number/

这个题目本质上是考察二进制位操作，利用v ^ v = 0的特性，很容易想到：

```java
	public int singleNumber(int[] nums) {
		int ret = 0;

		for (int num : nums) {
			ret ^= num;
		}

		return ret;
	}
```

[在 LeetCode 查看](https://leetcode-cn.com/problems/single-number/)
