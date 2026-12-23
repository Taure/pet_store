-module(pet_store_page).

-export([render/2]).

-spec render(module(), map()) -> {status, 200, map(), binary()}.
render(View, Bindings) ->
    Html = arizona_render:render_view_to_iolist(View, #{
        bindings => Bindings,
        layouts => [{pets_layout, render}]
    }),
    {status, 200, #{~"content-type" => ~"text/html; charset=utf-8"}, iolist_to_binary(Html)}.
