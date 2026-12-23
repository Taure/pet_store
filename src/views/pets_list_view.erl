-module(pets_list_view).
-include_lib("arizona/include/arizona_stateful.hrl").

-export([mount/1, render/1]).

-spec mount(az:bindings()) -> az:mount_ret().
mount(Bindings) ->
    {ok, Pets} = pet_store_repo:all(kura_query:from(pet)),
    {maps:merge(#{id => ~"pets-list", current_user => undefined}, Bindings#{pets => Pets}), #{}}.

-spec render(az:bindings()) -> az:template().
render(Bindings) ->
    ?html(
        {'div', [{id, ?get(id)}], [
            {h2, [], [~"All Pets"]},
            case ?get(pets) of
                [] ->
                    {p, [{class, ~"empty"}], [~"No pets yet. Add one below!"]};
                Pets ->
                    {table, [], [
                        {thead, [], [
                            {tr, [], [
                                {th, [], [~"Name"]},
                                {th, [], [~"Species"]},
                                {th, [], [~"Breed"]},
                                {th, [], [~"Age"]},
                                {th, [], [~"Weight"]}
                            ]}
                        ]},
                        {tbody, [], [
                            ?each(
                                fun(Pet) ->
                                    {tr, [], [
                                        {td, [], [maps:get(name, Pet, ~"")]},
                                        {td, [], [maps:get(species, Pet, ~"")]},
                                        {td, [], [text(maps:get(breed, Pet, undefined))]},
                                        {td, [], [format_integer(maps:get(age, Pet, undefined))]},
                                        {td, [], [format_float(maps:get(weight, Pet, undefined))]}
                                    ]}
                                end,
                                Pets
                            )
                        ]}
                    ]}
            end,
            case ?get(current_user) of
                undefined ->
                    {p, [{style, ~"margin-top: 2rem; text-align: center; color: #6b7280;"}], [
                        {a, [{href, ~"/login"}], [~"Log in"]},
                        ~" to add pets."
                    ]};
                _User ->
                    add_pet_form()
            end
        ]}
    ).

add_pet_form() ->
    ?html(
        {form, [{action, ~"/pets/create"}, {method, ~"post"}], [
            {h2, [], [~"Add a Pet"]},
            {'div', [{class, ~"form-grid"}], [
                {'div', [], [
                    {label, [{for, ~"name"}], [~"Name *"]},
                    {input, [{type, ~"text"}, {id, ~"name"}, {name, ~"name"}, required]}
                ]},
                {'div', [], [
                    {label, [{for, ~"species"}], [~"Species *"]},
                    {input, [{type, ~"text"}, {id, ~"species"}, {name, ~"species"}, required]}
                ]},
                {'div', [], [
                    {label, [{for, ~"breed"}], [~"Breed"]},
                    {input, [{type, ~"text"}, {id, ~"breed"}, {name, ~"breed"}]}
                ]},
                {'div', [], [
                    {label, [{for, ~"age"}], [~"Age"]},
                    {input, [{type, ~"number"}, {id, ~"age"}, {name, ~"age"}, {min, ~"0"}]}
                ]},
                {'div', [], [
                    {label, [{for, ~"weight"}], [~"Weight"]},
                    {input, [
                        {type, ~"number"},
                        {id, ~"weight"},
                        {name, ~"weight"},
                        {min, ~"0"},
                        {step, ~"0.1"}
                    ]}
                ]}
            ]},
            {button, [{type, ~"submit"}], [~"Add Pet"]}
        ]}
    ).

text(undefined) -> ~"";
text(Value) -> Value.

format_integer(undefined) -> ~"";
format_integer(N) -> integer_to_binary(N).

format_float(undefined) -> ~"";
format_float(F) -> float_to_binary(F, [{decimals, 1}]).
