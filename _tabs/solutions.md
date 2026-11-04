---
title: 算法题解
icon: fas fa-code
order: 2
excerpt: 按题型整理的 LeetCode 题解。
---

{% assign sols = site.categories["算法题解"] %}
{% if sols %}
{% assign tag_names = "" | split: "" %}
{% for post in sols %}
{% for tag in post.tags %}
{% assign tag_names = tag_names | push: tag %}
{% endfor %}
{% endfor %}
{% assign tag_names = tag_names | uniq | sort %}
{% for tag in tag_names %}

## {{ tag }}

{% assign group = site.tags[tag] | sort: "leetcode" %}
{% for post in group %}
{% if post.categories contains "算法题解" %}
- [{{ post.title }}]({{ post.url }}){% if post.difficulty %} {{ post.difficulty }}{% endif %}
{% endif %}
{% endfor %}
{% endfor %}
{% endif %}
