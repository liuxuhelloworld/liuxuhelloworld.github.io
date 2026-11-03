---
title: "5. 最长回文子串"
categories: ["算法题解"]
tags: ["字符串"]
leetcode: 5
difficulty: "★☆☆☆☆"
source: "https://leetcode-cn.com/problems/longest-palindromic-substring/"
---

# 问题5 最长回文子串 ★☆☆☆☆
https://leetcode-cn.com/problems/longest-palindromic-substring/

动态规划的解法见[问题5](2024-04-08-leetcode-dynamic-programming.md#problem_5)

我觉得所谓中心扩展解法就是暴力解法。。。，先以每个元素自身为中心左右扩展，再以相邻元素相等的组合为中心左右扩展。

```java
    public String longestPalindromeSubstring(String s) {
        if (s == null) {
            return null;
        }

        int len = s.length();

        String ret = "";

        for (int i = 0; i < len; i++) {
            String expanded = expand(s, i, i);
            if (expanded.length() > ret.length()) {
                ret = expanded;
            }

            if (i > 0 && s.charAt(i) == s.charAt(i-1)) {
                expanded = expand(s, i-1, i);
                if (expanded.length() > ret.length()) {
                    ret = expanded;
                }
            }
        }

        return ret;
    }

    private String expand(String s, int left, int right) {
        int len = s.length();
        int i = left - 1, j = right + 1;
        while (i >= 0 && j < len) {
            if (s.charAt(i) != s.charAt(j)) {
                break;
            }
            i--;
            j++;
        }

        return s.substring(i+1, j);
    }
```

<a id="problem_6"></a>

[在 LeetCode 查看](https://leetcode-cn.com/problems/longest-palindromic-substring/)
