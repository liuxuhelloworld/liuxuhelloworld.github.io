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

## isolation levels
The SQL standards defines four isolation levels, with specific rules for which changes are and aren't visible inside and outside a transaction. Lower isolation levels typically allow higher concurrency and have lower overhaed.

- READ UNCOMMITTED, in the READ UNCOMMITTED isolation level, transactions can view the results of uncommitted transactions. At this level, many problems can occur unless you really, really know that you are doing and have a good reason for doing it. This level is rarely used in practice, because its performance isn't much better than the other levels, which have many advantages. Reading uncommitted data is also knowns as a *dirty read*.
- READ COMMITTED, it satisfies the simple definition of isolation used earlier: a transaction will see only those changes made by transactions that were already committed when it began, and its changes won't be visible to others until it has committed. This level still alows what's known as a *nonrepeatable read*. This means you can run the same statement twice and see different data.
- REPEATABLE READ, REPEATABLE READ solves the problem that READ COMMITTED allows. It guarantees that any rows a transaction reads will "look the same" in subsequent reads within the same transaction, but in theory it still allows another tricky problem: *phantom reads*. Simply put, a phantom read can happen when you select some range of rows, another transaction inserts a new row into the range, and then you select the same range again; you will then see the new "phantom" row.
- SERIALIZABLE, the highest level of isolation, SERIALIZABLE, solves the phantom read problem by forcing transactions to be ordered so that they can't possibly conflict. In a nutshell, SERIALIZABLE places a lock on every row it reads. At this level, a lot of timeouts and lock contention can occur. We've rarely seen people use this isolation level, but your application's needs might force you to accept the decreased concurrency in favor of the data stability that results.

![ANSI isolation levels](../../../assets/images/mysql/mysql-ansi-sql-isolation-levels.jpg)

## deadlocks
A *deadlock* is when two or more transactions are mutually holding and requesting locks on the same resources, creating a cycle of dependencies. Deadlocks occur when transactions try to lock resources in a different order. They can happen whenever multiple transactions lock the same resources.

To combat this problem, database systems implement various forms of deadlock detection and timeouts. The more sophisticated systems, such as the InnoDB storage engine, will notice circular dependencies and return an error instantly. This can be a good thing, otherwise, deadlocks would manifest themselves as very slow queries. Others will give up after the query exceeds a lock wait timeout, which is not always good. The way InnoDB correctly handles deadlocks is to roll back the trasaction that has the fewest exclusive row locks (an approximate metric for which will be the easiest to roll back).

Lock behavior and order are storage engine-specific, so some storage engines might deadlock on a certain sequence of statements even though others won't. Deadlocks have a dual nature: some are unavoidable because of true data conflcts, and some are caused by how a storage engine works.

Deadlocks cannot be broken without rolling back one of the transactions, either partially or wholly. They are a fact of life in transactional systems, and your applications shoule be designed to handle them. Many applications can simply retry their transactions from the beginning.

## transaction logging
Transaction logging helps make transactions more efficient. Instead of updating the tables on disk each time a change occurs, the storage engine can change its in-memory copy of the data. This is very fast. The storage engine can then write a record of the change to the transaction log, which is on disk and therefore durable. This is also a relatively fast operation, because appending log events involves sequential I/O in one small area of the disk instead of random I/O in many places. Then, at some later time, a process can update the table on disk. Thus, most storage engines that uses this techinique (known as *write-ahead logging*) end up writing the changes to disk twice.

If there's a crash after the update is written to the transaction log but before the changes are made to the data itself, the storage engine can still recover the changes uppn restart. The recovery method varies between storage engines.

## transactions in MySQL
MySQL operates in **AUTOCOMMIT** mode by default. This means that unless you've explictly begun a transaction, it automatically executes each query in a separate transaction.

Certain commands, when issued during an open transaction, cause MySQL to commit the transaction before they execute. These are typically Data Definition Language (DDL) commands that make significant changes.

MySQL doesn't manage transactions at the server level. Instead, the underlying storage engines implement transactions themselves. This means you can't reliably mix different engines in a single transaction.

# Multiversion Concurrency Control (MVCC) 
Most of MySQL's transactional storage engines use row-level locking in conjunction with a technique for increasing concurrency known as *multiversion concurrency control*. MVCC is not unique to MySQL: Oracle, PostgreSQL, and some other database systems use it too, although there are significant differences because there is no standard for how MVCC should work.

MVCC works by keeping a snapshot of the data as it existed at some point in time. This means transactions can see a consistent view of the data, no matter how long they run. It also means different transactions can see different data in the same tables at the same time.

Each storage engine implements MVCC differently. InnoDB implements MVCC by storing with each row two additional, hidden values that record when the row was created and when it was expired (or deleted). Rather than storing the actual times at which these events occured, the row stores the system version number at the time each event occurred. This is a number that increments each time a transaction begins. Each transaction keeps it own record of the current system version, as of the time it began. Each query has to check each row's version numbers against the transaction's version.

MVCC works only with the **REPEATABLE READ** and **READ COMMITTED** isolation levels. **READ UNCOMMITTED** isn't MVCC-compatible because queries don't read the row version that's appropriate for their transaction version; they read the newest version, no matter that. **SERIALIZABLE** isn't MVCC-compatible because reads lock every row they return.

# MySQL's Storage Engines
MySQL stores each database (also called a *schema*) as a subdirectory of its data directory in the underlying filesystem. When you create a table, MySQL stores the table definition in a *.frm* file with the same name as the table. Because MySQL uses the filesystem to store database names and table definitions, case sensitivity depends on the platform. On a Windows MySQL instance, table and database names are case insensitive; on Unix-like systems, they are case sensitive.

Each storage engine stores the table's data and indexes differently, but the server itself handles the table definition.

## InnoDB
InnoDB is the default transactional storage engine for MySQL and the most important and broadly useful engine overall. It was designed for processing many short-lived transactions that usually complete rather than being rolled back. Its performance and automatic crash recovery make it popular for nontransactional storages needs, too. *You should use InnoDB for your tables unless you have a compelling need to use a different engine*.

InnoDB stores its data in a series of one or more data files that are collectively known as a *tablespace*.

InnoDB uses MVCC to achieve high concurrency, and it implements all four SQL standard isolation levels. It defaults to the **REPEATABLE READ** isolation level, and it has a *next-key locking* strategy that prevents phantom reads in this isolation level: rather than locking only the rows you've touched in a query, InnoDB locks gaps in the index structure as well, preventing phantoms from being inserted.

InnoDB tables are built on a *clustered index*. As a result, it provides very fast primary key lookups. However, *secondary indexes* (indexes that aren't the primary key) contain the primary key columns, so if your primary key is large, other indexes will also be large. You should strive for a small primary key if you'll have many indexes on a table. The storage format is platform-neutral, meaning you can copy the data and index files from an Intel-based server to a PowerPC or Sun SPARC without any trouble.

Which engine should you use? InnoDB is usually the right choice, which is why we're glad that Oracle made it the default engine in MySQL 5.5. The decision of which engine to use can be summed up by saying, "Use InnoDB unless you need a feature it doesn't provide, and for which there is no good alternative approach."

We prefer not to mix and match different storage engines unless absolutely needed. It makes things much more complicated and exposes you to a whole new set of potential bugs and edge-case behaviors. The interactions between the storage engines and the server are complex enough without adding multiple storage engines into the mix.

## table conversions
### ALTER TABLE
The easiest way to move a table from one engine to another is with an **ALTER TABLE** statement. MySQL will perform a row-by-row copy your old table into a new table. During that time, you'll probably be using all of the server's disk I/O capacity, and the original table will be read-locked while the conversion runs. So, take care before trying this technique on a busy table.

### dump and import
To gain more control over the conversion process, you might choose to first dump the table to a text file using the *mysqldump* utility. Once you've dumped the table, you can simply edit the dump file to adjust the **CREATE TABLE** statement it contains. Be sure to change the table name as well as its type, because you can't have two tables with the same name in the same database even if they are of different types. And *mysqldump* defaults to writing a **DROP TABLE** command before the **CREATE TABLE**, so you might lose your data if you are not careful.

### CREATE and SELECT
The third conversion technique is a compromise between the first mechanism's speed and the safety of the second. Rather than dumping the entire table or converting it all at once, create a new table and use MySQL's **INSERT ... SELECT** syntax to populate it. Be careful to lock the original table if needed to prevent getting an inconsistent copy of the data.