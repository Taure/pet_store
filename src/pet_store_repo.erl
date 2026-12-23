-module(pet_store_repo).
-behaviour(kura_repo).

-export([
    config/0,
    start/0,
    all/1,
    get/2,
    get_by/2,
    one/1,
    insert/1,
    update/1,
    delete/1,
    delete_all/1,
    transaction/1,
    query/2
]).

config() ->
    Database = application:get_env(pet_store, database, <<"pet_store_dev">>),
    #{
        pool => pet_store_repo,
        database => Database,
        hostname => <<"localhost">>,
        port => application:get_env(pet_store, db_port, 5432),
        username => <<"postgres">>,
        password => <<"postgres">>,
        pool_size => 10
    }.

start() -> kura_repo_worker:start(?MODULE).
all(Q) -> kura_repo_worker:all(?MODULE, Q).
get(Schema, Id) -> kura_repo_worker:get(?MODULE, Schema, Id).
get_by(Schema, Clauses) -> kura_repo_worker:get_by(?MODULE, Schema, Clauses).
one(Q) -> kura_repo_worker:one(?MODULE, Q).
insert(CS) -> kura_repo_worker:insert(?MODULE, CS).
update(CS) -> kura_repo_worker:update(?MODULE, CS).
delete(CS) -> kura_repo_worker:delete(?MODULE, CS).
delete_all(Q) -> kura_repo_worker:delete_all(?MODULE, Q).
transaction(Fun) -> kura_repo_worker:transaction(?MODULE, Fun).
query(SQL, Params) -> kura_repo_worker:query(?MODULE, SQL, Params).
