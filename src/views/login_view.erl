-module(login_view).
-include_lib("arizona/include/arizona_stateful.hrl").

-export([mount/1, render/1]).

-spec mount(az:bindings()) -> az:mount_ret().
mount(Bindings) ->
    {maps:merge(#{id => ~"login", error => undefined}, Bindings), #{}}.

-spec render(az:bindings()) -> az:template().
render(Bindings) ->
    ?html(
        {'div', [{id, ?get(id)}], [
            {h2, [], [~"Log In"]},
            case ?get(error) of
                undefined ->
                    ~"";
                Msg ->
                    {'div',
                        [
                            {style,
                                ~"background: #fee2e2; color: #991b1b; padding: 1rem; border-radius: 4px; margin-bottom: 1rem;"}
                        ],
                        [{p, [], [Msg]}]}
            end,
            {form, [{action, ~"/login"}, {method, ~"post"}], [
                {'div', [{class, ~"form-grid"}], [
                    {'div', [], [
                        {label, [{for, ~"email"}], [~"Email"]},
                        {input, [
                            {type, ~"email"}, {id, ~"email"}, {name, ~"email"}, required
                        ]}
                    ]},
                    {'div', [], [
                        {label, [{for, ~"password"}], [~"Password"]},
                        {input, [
                            {type, ~"password"}, {id, ~"password"}, {name, ~"password"}, required
                        ]}
                    ]}
                ]},
                {button, [{type, ~"submit"}], [~"Log In"]}
            ]},
            {p, [{style, ~"margin-top: 1rem;"}], [
                ~"Don't have an account? ",
                {a, [{href, ~"/register"}], [~"Register"]}
            ]}
        ]}
    ).
