---
title: "344. 反转字符串"
categories: ["算法题解"]
tags: ["其他"]
leetcode: 344
difficulty: "☆☆☆☆☆"
source: "https://leetcode-cn.com/problems/reverse-string/"
---

# 问题344 反转字符串 ☆☆☆☆☆
https://leetcode-cn.com/problems/reverse-string/

无需赘述。

```java
	public void reverseString(char[] s) {
		for (int i = 0, j = s.length - 1; i < j; i++, j--) {
			char tmp = s[i];
			s[i] = s[j];
			s[j] = tmp;
		}
	}
```

[在 LeetCode 查看](https://leetcode-cn.com/problems/reverse-string/)
