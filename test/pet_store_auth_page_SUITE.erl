-module(pet_store_auth_page_SUITE).

-include_lib("common_test/include/ct.hrl").
-include_lib("stdlib/include/assert.hrl").

-export([
    all/0,
    init_per_suite/1,
    end_per_suite/1,
    init_per_testcase/2,
    end_per_testcase/2
]).

-export([
    register_valid/1,
    register_invalid/1,
    login_valid/1,
    login_invalid/1,
    logout/1,
    create_pet_logged_in/1,
    create_pet_not_logged_in/1,
    index_anonymous/1,
    index_logged_in/1,
    index_blank_fields/1,
    login_page/1,
    register_page/1
]).

-define(BASE_URL, "http://localhost:8085").

all() ->
    [
        register_valid,
        register_invalid,
        login_valid,
        login_invalid,
        logout,
        create_pet_logged_in,
        create_pet_not_logged_in,
        index_anonymous,
        index_logged_in,
        index_blank_fields,
        login_page,
        register_page
    ].

init_per_suite(Config) ->
    application:ensure_all_started(inets),
    case application:ensure_all_started(pet_store) of
        {ok, _} ->
            ok;
        {error, {pet_store, {bad_return, _}}} ->
            %% App already running from previous suite
            ok
    end,
    Config.

end_per_suite(_Config) ->
    application:stop(pet_store),
    ok.

init_per_testcase(_TC, Config) ->
    cleanup(),
    Config.

end_per_testcase(_TC, _Config) ->
    ok.

%%--------------------------------------------------------------------
%% Tests
%%--------------------------------------------------------------------

register_valid(_Config) ->
    {302, Headers, _} = post(
        "/register",
        "email=reg%40example.com&password=password123456&password_confirmation=password123456"
    ),
    ?assertEqual("/", proplists:get_value("location", Headers)).

register_invalid(_Config) ->
    {200, _, Body} = post("/register", "email=bad&password=short&password_confirmation=nope"),
    ?assertNotEqual(nomatch, binary:match(Body, <<"Register">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"has invalid format">>)).

login_valid(_Config) ->
    register_and_get_cookie(),
    {302, Headers, _} = post("/login", "email=test%40example.com&password=password123456"),
    ?assertEqual("/", proplists:get_value("location", Headers)).

login_invalid(_Config) ->
    {200, _, Body} = post("/login", "email=nobody%40example.com&password=wrongpassword1"),
    ?assertNotEqual(nomatch, binary:match(Body, <<"Invalid email or password">>)).

logout(_Config) ->
    Cookie = register_and_get_cookie(),
    {302, Headers, _} = post("/logout", [{"Cookie", Cookie}], ""),
    ?assertEqual("/", proplists:get_value("location", Headers)).

create_pet_logged_in(_Config) ->
    Cookie = register_and_get_cookie(),
    {302, Headers, _} = post("/pets/create", [{"Cookie", Cookie}], "name=Luna&species=cat"),
    ?assertEqual("/", proplists:get_value("location", Headers)).

create_pet_not_logged_in(_Config) ->
    {302, Headers, _} = post("/pets/create", "name=Luna&species=cat"),
    ?assertEqual("/login", proplists:get_value("location", Headers)).

index_anonymous(_Config) ->
    {200, Headers, Body} = get_page("/", []),
    ?assertEqual("text/html; charset=utf-8", proplists:get_value("content-type", Headers)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"<!DOCTYPE html>">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"All Pets">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"No pets yet">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"to add pets.">>)),
    ?assertEqual(nomatch, binary:match(Body, <<"action=\"/pets/create\"">>)).

index_logged_in(_Config) ->
    Cookie = register_and_get_cookie(),
    {302, _, _} = post(
        "/pets/create",
        [{"Cookie", Cookie}],
        "name=Luna&species=cat&breed=Siamese&age=3&weight=4.2"
    ),
    {200, _, Body} = get_page("/", [{"Cookie", Cookie}]),
    ?assertNotEqual(nomatch, binary:match(Body, <<"test@example.com">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"Luna">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"Siamese">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"4.2">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"action=\"/pets/create\"">>)),
    ?assertNotEqual(nomatch, binary:match(Body, <<"action=\"/logout\"">>)).

index_blank_fields(_Config) ->
    Cookie = register_and_get_cookie(),
    {302, _, _} = post("/pets/create", [{"Cookie", Cookie}], "name=Rex&species=dog"),
    {200, _, Body} = get_page("/", []),
    ?assertNotEqual(nomatch, binary:match(Body, <<"Rex">>)),
    ?assertEqual(nomatch, binary:match(Body, <<"undefined">>)).

login_page(_Config) ->
    {200, _, Body} = get_page("/login", []),
    ?assertNotEqual(nomatch, binary:match(Body, <<"action=\"/login\"">>)).

register_page(_Config) ->
    {200, _, Body} = get_page("/register", []),
    ?assertNotEqual(nomatch, binary:match(Body, <<"action=\"/register\"">>)).

%%--------------------------------------------------------------------
%% Helpers
%%--------------------------------------------------------------------

get_page(Path, Headers) ->
    response(httpc:request(get, {?BASE_URL ++ Path, Headers}, [], [{body_format, binary}])).

post(Path, Form) ->
    post(Path, [], Form).

post(Path, Headers, Form) ->
    response(
        httpc:request(
            post,
            {?BASE_URL ++ Path, Headers, "application/x-www-form-urlencoded", Form},
            [{autoredirect, false}],
            [{body_format, binary}]
        )
    ).

response({ok, {{_, Status, _}, Headers, Body}}) when
    is_integer(Status), is_list(Headers), is_binary(Body)
->
    {Status, [{Name, Value} || {Name, Value} <- Headers, is_list(Name), is_list(Value)], Body}.

register_and_get_cookie() ->
    {302, Headers, _} = post(
        "/register",
        "email=test%40example.com&password=password123456&password_confirmation=password123456"
    ),
    string:join([hd(string:split(V, ";")) || {"set-cookie", V} <- Headers], "; ").

cleanup() ->
    pet_store_repo:query(<<"TRUNCATE TABLE user_tokens RESTART IDENTITY CASCADE">>, []),
    pet_store_repo:query(<<"TRUNCATE TABLE users RESTART IDENTITY CASCADE">>, []),
    pet_store_repo:query(<<"TRUNCATE TABLE pets RESTART IDENTITY CASCADE">>, []).
