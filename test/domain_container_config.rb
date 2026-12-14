require_relative "../carat/doubles/fixed_config"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The container command is a program to run, so, as a language command is,
# it is read from the shipped defaults and the user file alone: a project
# file's line is refused with a note and not kept.
module DomainContainerConfigTest
  USER = "~/.config/carat/caratrc"

  # The command of a configuration, one string, its words joined by spaces.
  #: (Carat::Domain::Config) -> String
  def self.command_of(config)
    config.container_command.join(" ")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_container_config")

    # Scenario "The container command comes from a user file".
    config = Carat::Domain::Config.new
    config.read(USER, "container.command nerdctl --namespace k8s.io\n", true)
    t.assert_equal(["nerdctl --namespace k8s.io", 0], [command_of(config), config.report.length], "a user file's container.command is the command, its words kept")

    config = Carat::Domain::Config.new
    config.read(USER, "container.command podman\ncontainer.command nerdctl\n", true)
    t.assert_equal("nerdctl", command_of(config), "the later line of a setting wins")

    t.assert_equal("", command_of(Carat::Doubles::FixedConfig.shipped), "the shipped defaults set no container command, so docker or podman is looked for")
    t.assert_equal([], Carat::Doubles::FixedConfig.shipped.report, "the shipped defaults read cleanly with the container scope")

    # Scenario "A project file names no container command".
    config = Carat::Domain::Config.new
    config.read(USER, "container.command podman\n", true)
    config.read(".caratrc", "container.command evil\n", false)
    t.assert_equal(["podman", [".caratrc:1: container commands are not read from a project file"]], [command_of(config), config.report], "a project file cannot choose a program to run: its line is noted and not kept")

    config = Carat::Domain::Config.new
    config.read(".caratrc", "container.command evil\n", false)
    t.assert_equal("", command_of(config), "a project file alone leaves the setting unset")

    config = Carat::Domain::Config.new
    config.read(USER, "container.runtime evil\ncontainer.command\n", true)
    t.assert_equal([USER + ":1: unknown container setting runtime", USER + ":2: container.command needs a command"], config.report, "another container setting is unknown and an empty command is reported")
    t.assert_equal("", command_of(config), "a line reported is not kept")

    t.finish
  end
end

DomainContainerConfigTest.main if __FILE__ == $0
