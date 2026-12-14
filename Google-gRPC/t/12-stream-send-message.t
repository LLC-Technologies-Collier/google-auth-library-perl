#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;

use lib 'lib';
use Google::gRPC::Stream;

# Test send_message() and finish_write() methods

subtest 'send_message basic functionality' => sub {
    my $stream = Google::gRPC::Stream->new(
        stream_id => 1,
        channel => {
            send_stream_data => sub { },
        },
    );

    ok($stream, 'Stream object created');

    # Test that send_message exists
    can_ok($stream, 'send_message');
};

subtest 'send_message state validation' => sub {
    my $stream = Google::gRPC::Stream->new(
        stream_id => 1,
        channel => {
            send_stream_data => sub { },
        },
    );

    # Set state to half_closed_local
    $stream->state('half_closed_local');

    # send_message should croak when stream is half_closed_local
    eval {
        $stream->send_message('test');
    };
    like($@, qr/Cannot send: stream already half_closed_local/, 'Croaks on half_closed_local state');

    # Reset state
    $stream->state('open');
    ok($stream->state eq 'open', 'State reset to open');
};

subtest 'finish_write state handling' => sub {
    my $stream = Google::gRPC::Stream->new(
        stream_id => 1,
        channel => {
            send_stream_data => sub { },
        },
    );

    # finish_write should return 1 if already half_closed_local
    $stream->state('half_closed_local');
    my $result = $stream->finish_write();
    ok($result eq '1' || $result == 1, 'finish_write returns 1 for half_closed_local state');

    # finish_write should croak if already closed
    $stream->state('closed');
    eval {
        $stream->finish_write();
    };
    like($@, qr/Cannot finish_write: stream already closed/, 'Croaks on closed state');
};

done_testing();
