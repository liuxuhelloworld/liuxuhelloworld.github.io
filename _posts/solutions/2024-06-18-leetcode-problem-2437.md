---
title: "2437. 有效时间的数目"
categories: ["算法题解"]
tags: ["其他"]
leetcode: 2437
difficulty: "☆☆☆☆☆"
source: "https://leetcode.cn/problems/number-of-valid-clock-times/"
---

# 问题2437 有效时间的数目 ☆☆☆☆☆
https://leetcode.cn/problems/number-of-valid-clock-times/

题目的解答思路不难，但我觉得这个题目还是能考察下代码能力的，尤其是能不能把代码写得简单清晰易理解。

```java
	public int countTime(String time) {
		char[] chars = time.toCharArray();
		boolean hourHighQuestionMark = chars[0] == '?';
		boolean hourLowQuestionMark = chars[1] == '?';
		boolean minuteHighQuestionMark = chars[3] == '?';
		boolean minuteLowQuestionMark = chars[4] == '?';

		int hours = 1;
		if (hourHighQuestionMark && hourLowQuestionMark) {
			hours = 24;
		} else {
			if (hourHighQuestionMark) {
				if (chars[1] > '3') {
					hours = 2;
				} else {
					hours = 3;
				}
			} else if (hourLowQuestionMark) {
				if (chars[0] < '2') {
					hours = 10;
				} else {
					hours = 4;
				}
			}
		}

		int minutes = 1;
		if (minuteHighQuestionMark) {
			minutes *= 6;
		}
		if (minuteLowQuestionMark) {
			minutes *= 10;
		}

		return hours * minutes;
	}
```

[在 LeetCode 查看](https://leetcode.cn/problems/number-of-valid-clock-times/)
