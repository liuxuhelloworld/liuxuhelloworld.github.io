---
title: "231. 2的幂"
categories: ["算法题解"]
tags: ["位操作"]
leetcode: 231
difficulty: "★☆☆☆☆"
source: "https://leetcode-cn.com/problems/power-of-two/"
---

# 问题231 2的幂 ★☆☆☆☆
https://leetcode-cn.com/problems/power-of-two/

2的幂有什么特点呢？2的幂的二进制表示中只有一个二进制位1，因此，利用n&(n-1)很容易判断是否是2的幂。

```java
	public boolean isPowerOfTwo(int n) {
		return n > 0 && (n & (n-1)) == 0;
	}
```

[在 LeetCode 查看](https://leetcode-cn.com/problems/power-of-two/)
