#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;

use lib 'lib';
use Google::gRPC::Client;

# Test the new streaming modes in Client::stream()

subtest 'stream validates type parameter' => sub {
    my $client = Google::gRPC::Client->new(
        target => 'localhost:443',
        offline => 1,
    );

    # Valid types should work
    ok($client, 'Client object created');

    # Invalid type should croak
    eval {
        $client->stream(
            service        => 'TestService',
            method         => 'TestMethod',
            type           => 'invalid_type',
        );
    };
    like($@, qr/Invalid type 'invalid_type': must be unary, server_stream, client_stream, or bidi/, 'Invalid type rejected');
};

subtest 'stream validates required request for unary and server_stream' => sub {
    my $client = Google::gRPC::Client->new(
        target => 'localhost:443',
        offline => 1,
    );

    # Unary without request should croak
    eval {
        $client->stream(
            service        => 'TestService',
            method         => 'TestMethod',
            type           => 'unary',
        );
    };
    like($@, qr/Missing required 'request' parameter for unary/, 'Unary without request rejected');

    # Server_stream without request should croak
    eval {
        $client->stream(
            service        => 'TestService',
            method         => 'TestMethod',
            type           => 'server_stream',
        );
    };
    like($@, qr/Missing required 'request' parameter for server_stream/, 'Server_stream without request rejected');
};

subtest 'stream accepts request => undef for client_stream and bidi' => sub {
    my $client = Google::gRPC::Client->new(
        target => 'localhost:443',
        offline => 1,
    );

    # client_stream with request => undef should work
    eval {
        my $stream = $client->stream(
            service        => 'TestService',
            method         => 'TestMethod',
            request        => undef,
            response_class => 'TestResponse',
            type           => 'client_stream',
        );
        ok($stream, 'client_stream with request => undef works');
    };
    is($@, '', 'client_stream with request => undef succeeds');

    # bidi with request => undef should work
    eval {
        my $stream = $client->stream(
            service        => 'TestService',
            method         => 'TestMethod',
            request        => undef,
            response_class => 'TestResponse',
            type           => 'bidi',
        );
        ok($stream, 'bidi with request => undef works');
    };
    is($@, '', 'bidi with request => undef succeeds');
};

subtest 'streaming_call alias works' => sub {
    my $client = Google::gRPC::Client->new(
        target => 'localhost:443',
        offline => 1,
    );

    can_ok($client, 'streaming_call');

    eval {
        my $stream = $client->streaming_call(
            service        => 'TestService',
            method         => 'TestMethod',
            request        => undef,
            response_class => 'TestResponse',
            type           => 'client_stream',
        );
        ok($stream, 'streaming_call alias works');
    };
    is($@, '', 'streaming_call alias succeeds');
};

done_testing();
