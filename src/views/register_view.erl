-module(register_view).
-include_lib("arizona/include/arizona_stateful.hrl").

-export([mount/1, render/1]).

-spec mount(az:bindings()) -> az:mount_ret().
mount(Bindings) ->
    {maps:merge(#{id => ~"register", errors => #{}}, Bindings), #{}}.

-spec render(az:bindings()) -> az:template().
render(Bindings) ->
    ?html(
        {'div', [{id, ?get(id)}], [
            {h2, [], [~"Register"]},
            case ?get(errors) of
                Errors when is_map(Errors), map_size(Errors) > 0 ->
                    {'div',
                        [
                            {style,
                                ~"background: #fee2e2; color: #991b1b; padding: 1rem; border-radius: 4px; margin-bottom: 1rem;"}
                        ],
                        [?each(fun(Msg) -> {p, [], [Msg]} end, maps:values(Errors))]};
                _ ->
                    ~""
            end,
            {form, [{action, ~"/register"}, {method, ~"post"}], [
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
                            {type, ~"password"},
                            {id, ~"password"},
                            {name, ~"password"},
                            required,
                            {minlength, ~"8"}
                        ]}
                    ]},
                    {'div', [], [
                        {label, [{for, ~"password_confirmation"}], [~"Confirm Password"]},
                        {input, [
                            {type, ~"password"},
                            {id, ~"password_confirmation"},
                            {name, ~"password_confirmation"},
                            required
                        ]}
                    ]}
                ]},
                {button, [{type, ~"submit"}], [~"Register"]}
            ]},
            {p, [{style, ~"margin-top: 1rem;"}], [
                ~"Already have an account? ",
                {a, [{href, ~"/login"}], [~"Log in"]}
            ]}
        ]}
    ).
