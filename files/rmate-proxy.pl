#!/usr/bin/env perl

#
# (c) copyright 2017-2018 Jordan Webb
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

use strict; use IO::Socket::UNIX; use IO::Select;

our $U = IO::Socket::UNIX->new($ARGV[0]) or die "$!";
our $S = IO::Select->new(\*STDIN, $U);
map { $_->blocking(0) or die "$!" } $S->handles;
our ($TIMEOUT, $BUFFER);

while (my @in = $S->can_read($TIMEOUT)) {
  HANDLE: for my $in (@in) {
    my $out = $in eq $U ? \*STDOUT : $U;
    unless (read $in, $BUFFER, 1024) {
      shutdown($U, $in eq $U ? 1 : 0); close($out) unless $out eq $U;
      $S->remove($in); $TIMEOUT = 0; next HANDLE;
    }
    print $out $BUFFER; $out->flush();
  }
}
