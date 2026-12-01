```
SHOW VARIABLES LIKE 'autocommit';
```

隔离级别：
```
SELECT @@transaction_isolation
SELECT @@global.transaction_isolation

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
```

查看表信息：
```sql
SHOW TABLE STATUS
SHOW TABLE STATUS LIKE 'mytable'
```