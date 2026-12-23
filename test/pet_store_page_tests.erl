-module(pet_store_page_tests).

-include_lib("eunit/include/eunit.hrl").

login_test() ->
    Body = body(login_view, #{}),
    ?assert(has(Body, ~"<!DOCTYPE html>")),
    ?assert(has(Body, ~"<title>Pet Store</title>")),
    ?assert(has(Body, ~"<form action=\"/login\" method=\"post\">")),
    ?assert(has(Body, ~"<a href=\"/register\">Register</a>")),
    ?assertNot(has(Body, ~"#fee2e2")).

login_error_test() ->
    Body = body(login_view, #{error => ~"Invalid email or password"}),
    ?assert(has(Body, ~"Invalid email or password<")).

login_escapes_error_test() ->
    Body = body(login_view, #{error => ~"<script>x</script>"}),
    ?assertNot(has(Body, ~"<script>x</script>")),
    ?assert(has(Body, ~"&lt;script&gt;")).

register_test() ->
    Body = body(register_view, #{}),
    ?assert(has(Body, ~"<form action=\"/register\" method=\"post\">")),
    ?assert(has(Body, ~"name=\"password_confirmation\"")),
    ?assertNot(has(Body, ~"#fee2e2")).

register_errors_test() ->
    Body = body(register_view, #{
        errors => #{
            email => ~"has invalid format", password => ~"should be at least 12 character(s)"
        }
    }),
    ?assert(has(Body, ~"has invalid format<")),
    ?assert(has(Body, ~"should be at least 12 character(s)<")).

nav_anonymous_test() ->
    Body = body(login_view, #{}),
    ?assert(has(Body, ~"<a href=\"/login\">Log In</a>")),
    ?assertNot(has(Body, ~"class=\"logout-form\"")).

nav_user_test() ->
    Body = body(login_view, #{current_user => #{email => ~"luna@example.com"}}),
    ?assert(has(Body, ~"luna@example.com")),
    ?assert(has(Body, ~"class=\"logout-form\"")),
    ?assertNot(has(Body, ~"<a href=\"/login\">Log In</a>")).

content_type_test() ->
    {status, 200, Headers, _} = pet_store_page:render(login_view, #{}),
    ?assertEqual(~"text/html; charset=utf-8", maps:get(~"content-type", Headers)).

body(View, Bindings) ->
    {status, 200, _, Body} = pet_store_page:render(View, Bindings),
    Body.

has(Body, Part) ->
    binary:match(Body, Part) =/= nomatch.
