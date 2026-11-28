%@doc Unit tests for cstring decoding in bson_binary.
-module(bson_cstring_tests).

-include_lib("eunit/include/eunit.hrl").

cstring_test() ->
	?assertEqual({<<>>, <<"rest">>}, bson_binary:get_cstring(<<0, "rest">>)),
	?assertEqual({<<"abc">>, <<>>}, bson_binary:get_cstring(<<"abc", 0>>)),
	?assertEqual({<<"a">>, <<"b", 0>>}, bson_binary:get_cstring(<<"a", 0, "b", 0>>)),
	Long = binary:copy(<<"k">>, 5000),
	?assertEqual({Long, <<1, 2>>}, bson_binary:get_cstring(<<Long/binary, 0, 1, 2>>)),
	Utf8 = <<"Pécel"/utf8>>,
	?assertEqual({Utf8, <<>>}, bson_binary:get_cstring(<<Utf8/binary, 0>>)).

cstring_without_terminator_is_an_error_test() ->
	?assertError(_, bson_binary:get_cstring(<<"abc">>)),
	?assertError(_, bson_binary:get_cstring(<<>>)).

decode_regex_and_keys_test() ->
	Doc = {'query', {name, {regex, <<"^a.*b$">>, <<"i">>}}, 'Ünï', 1},
	{Doc1, <<>>} = bson_binary:get_document(bson_binary:put_document(Doc)),
	?assertEqual(Doc, Doc1).
