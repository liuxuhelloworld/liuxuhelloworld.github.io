MySQL's most unusual and important feature is its storage-engine architecture, whose design separates query processing and other server tasks from data storage and retrieval. This separation of concerns lets you choose how your data is stored and what performance, features, and other characteristics you want.

# MySQL's Logical Architecture
![mysql-server-logical-architecture](../../../assets/images/mysql/mysql-server-logical-architecture.jpg)

- connection handling, authentication, security, and so forth
- query parsing, analysis, optimization, caching, built-in functions, stored procedures, triggers, views, ...
- storage engines

MySQL server communicates with storage engines through the *storage engine API*. This interface hides differences between storage engines and makes them largely transparent at the query layer.

MySQL parses queries to create an internal structure (the parse tree), and then applies a variety of optimizations. These can include rewriting the query, determining the order in which it will read tables, choosing which indexes to use, and so on. You can pass hints to the optimizer through special keywords in the query, affecting its decision-making process. You can also ask the server to explain various aspects of optimization. This lets you know what decisions the server is making and gives you a reference point for reworking queries, schemas, and settings to make everything run as efficiently as possible.

The optimizer does not really care what storage engine a particular table uses, but the storage engine does affect how the server optimizes the query. The optimizer asks the storage engine about some of its capabilities and the cost of certain operations, and for statistics on the table data.

# Concurrency Control
Anytime more than one query needs to change data at the same time, the problem of currency control arises. MySQL has to do this at two levels: the server level and the storage engine level.

Systems that deal with concurrent read/write access typically implement a locking system that consists of two lock types. These locks are usually known as *shared locks* and *exclusive locks*, or *read locks* and *write locks*. Read locks on a resource are shared, or mutually nonblocking: many clients can read from a resource at the same time and not interfere with each other. Write locks, on the other hand, are exclusive. Write locks block both read locks and other write locks, because the only safe policy is to have a single client writing to the resource at a given time and to prevent all reads when a client is writing.

One way to improve the concurrency of a shared resource is to be more selective about what you lock. Rather than locking the entire resource, lock only the part that contains the data you need to change. Better yet, lock only the exact piece of data you plan to change. Minimizing the amount of data that you lock at any one time lets changes to a given resource occur simultaneously, as long as they don't conflict with each other.

The problem is locks consume resources. Every lock operation, getting a lock, checking to see whether a lock is free, releasing a lock, and so on, has overhead. If the system spends too much time managing locks instead of storing and retrieving data, peformance can suffer.

A locking strategy is a compromise between lock overhead and data safety, and that compromise affects performance. Most commercial database servers don't give you much choice: you get what is known as row-level locking in your tables, with a variety of often complex ways to give good performance with many locks.

MySQL, on the other hand, does offer choices. Its storage engines can implement their own locking policies and lock granularities. Lock management is a very important decision in storage engine design; fixing the granularity at a certain level can give better performance for certain uses, yet make that engine less suited for other purposes. Because MySQL offer multiple storage engines, it doesn't require a single general-purpose solution.

The most basic locking strategy available in MySQL, and the one with the lowest overhead, is *table locks*. Although storage engines can manage their own locks, MySQL itself also uses a variety of locks that are effectively table-level for various purposes. For instance, the server uses a table-level lock for statements such as **ALTER TABLE**, regardless of the storage engine.

The locking style that offers the greatest concurrency (and carries the greatest overhead) is the use of *row locks*. Row-level locking, as this strategy is commonly known, is available in the InnoDB and XtraDB storage engines, among others. Row locks are implemented in the storage engine, not the server.

# Transactions
A transaction is a group of SQL queries that are treated *atomically*, as a single unit of work. If the database engine can apply the entire group of queries to a database, it does so, but if any of them can't be done because of a crash or other reason, none of them is applied. It's all or nothing.

Transactions aren't enough unless the system passes the *ACID test*. ACID stands for Atomicity, Consistency, Isolation, and Durability. These are tightly related criteria that a well-behaved transaction processing system must meet.

Atomicity: a transaction must function as a single indivisible unit of work so that the entire transaction is either applied or rolled back. When transactions are atomic, there is no such thing as a partially completed transaction. It is all or nothing.

Consistency: the database should always move from one consistent state to the next.

Isolation: the results of a transaction are **usually** invisible to other transactions until the transaction is complete.

Durability: once committed, a transaction's changes are permanent. This means the changes must be recorded such that data won't be lost in a system crash. Durability is a slightly fuzzy concept, however, because there are usually many levels. Some durability strategies provide a stronger safety guarantee than others, and nothing is ever 100% durable (if the database itself were truly durable, then how could backups increase durability?).

An ACID-compliant database server has to do all sorts of complicated things you might not realize to provide ACID guarantees. A database server with ACID transactions also generally requires more CPU power, memory, and disk space than one without them.