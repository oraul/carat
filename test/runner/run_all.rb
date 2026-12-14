# The test runner in one program: every shard of test/runner/shard_K.rb
# required, so every test is compiled together, as before the runner was
# split. make test-build compiles the shards side by side instead and
# writes build/test/run_all, which runs a test from the shard that holds it;
# this file is the root of make analysis-budget, make diagnose, and make
# build-baseline, which measure the whole. Each test is a module named
# after its file whose main is the test; the runner runs the one its
# argument names, in a process of its own. spin treats only test/*.rb as
# test programs, so this file, one directory down, is not run as a test of
# its own.
require_relative "shard_1"
require_relative "shard_2"
require_relative "shard_3"
require_relative "shard_4"

name = ARGV[0].to_s
unless RunnerShard1.run(name) || RunnerShard2.run(name) || RunnerShard3.run(name) || RunnerShard4.run(name)
  STDERR.puts "run_all: unknown test #{name.inspect}; add it to a shard under test/runner/"
  exit 2
end
