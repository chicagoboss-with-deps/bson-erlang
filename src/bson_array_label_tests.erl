%@doc Unit tests for array encoding in bson_binary.
-module(bson_array_label_tests).

-include_lib("eunit/include/eunit.hrl").

%% the encoding the old code produced for array labels ("0", "1", ... via bson:utf8/1)
old_array_label(N) -> bson:utf8(integer_to_list(N)).

array_labels_unchanged_test() ->
	[?assertEqual(old_array_label(N), integer_to_binary(N)) || N <- lists:seq(0, 20000)].

array_round_trip_test() ->
	Doc = {a, [1, <<"x">>, [2, 3], {b, [true, null]}], c, lists:seq(1, 25)},
	Bin = bson_binary:put_document(Doc),
	%% bytes for {k, [7, 8]}: document(len, 0x04 "k" array(len, 0x10 "0" int32 7, 0x10 "1" int32 8, 0), 0)
	?assertEqual(<<27,0,0,0, 4,$k,0, 19,0,0,0, 16,$0,0, 7,0,0,0, 16,$1,0, 8,0,0,0, 0, 0>>,
		bson_binary:put_document({k, [7, 8]})),
	{Doc1, <<>>} = bson_binary:get_document(Bin),
	?assertEqual({a, [1, <<"x">>, [2, 3], {b, [true, undefined]}], c, lists:seq(1, 25)}, Doc1).

