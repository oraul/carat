require_relative "../domain/path_info"

module Carat
  module Ports
    # The file system as the use cases see it. Errors raise StandardError
    # subclasses, which the use cases turn into Vim's messages.
    class FilePort
      # Returns the text of the regular file at path, of at most limit
      # bytes. Raises IOError with "Is a directory" for a directory, "Not
      # a regular file" for a FIFO, a device, or a socket, and "File too
      # large" for a longer file; it never waits for a writer and never
      # reads more than limit and one bytes.
      # @rbs path: String
      # @rbs limit: Integer
      def read(path, limit)
        raise NotImplementedError, "FilePort#read"
      end

      # Returns the text as read does, but raises when path is a symbolic
      # link at the open, so a path checked by stat and swapped for a link
      # before the read is refused, not followed.
      # @rbs path: String
      # @rbs limit: Integer
      def read_no_link(path, limit)
        raise NotImplementedError, "FilePort#read_no_link"
      end

      #: (String, String) -> void
      def write(path, text)
        raise NotImplementedError, "FilePort#write"
      end

      # Creates an empty regular file at path, raising when anything is
      # there, a symbolic link included, which it never follows: a link
      # planted after a caller's checks is refused, not written through.
      #: (String) -> void
      def create(path)
        raise NotImplementedError, "FilePort#create"
      end

      # Creates an empty regular file named name, or a directory when
      # directory, in the directory dir, one name with no slash (raising
      # for an empty name, ".", "..", and a name holding a slash), and
      # answers true; answers false, creating nothing, when dir, as the
      # open that reached it resolved it, with every link, is not root
      # with its links resolved or inside it. The check is of the
      # directory the create then acts in, not of a path a link may have
      # been swapped into since an earlier check. Raises when anything is
      # at the name, a symbolic link included, which it never follows.
      #: (String, String, String, bool) -> bool
      def create_within(root, dir, name, directory)
        raise NotImplementedError, "FilePort#create_within"
      end

      # Creates a regular file at path readable and writable by its owner
      # alone (mode 0600) holding text, raising when anything is there, a
      # symbolic link included, which it never follows: what it makes is
      # always a new file, never a write through a planted link.
      #: (String, String) -> void
      def create_private(path, text)
        raise NotImplementedError, "FilePort#create_private"
      end

      # Returns whether a file or directory exists at path.
      # @rbs path: String
      def exist?(path)
        raise NotImplementedError, "FilePort#exist?"
      end

      # Returns the sorted names of the entries in the directory.
      # @rbs dir: String
      def list(dir)
        raise NotImplementedError, "FilePort#list"
      end

      # Returns the sorted names of at most limit entries of the directory,
      # the first limit the system gives, so a huge directory costs limit
      # reads; raises when the path is not a directory.
      # @rbs dir: String
      # @rbs limit: Integer
      def list_first(dir, limit)
        raise NotImplementedError, "FilePort#list_first"
      end

      # Returns the Domain::PathInfo of the path: size in bytes, mtime in
      # seconds, directory and regular (following a link), and symlink (the
      # path itself); PathInfo.missing when nothing is there, while a link to
      # nothing exists as a link of size 0.
      # The base answers PathInfo.missing rather than raising: at Spinel
      # f34005bf a versioned entry joins a raising base's nil into the
      # overrides' return, and the result's readers go unresolved
      # (spinel-notes, Known miscompilations).
      # @rbs path: String
      def stat(path)
        Domain::PathInfo.missing
      end

      # Returns the absolute path with every symbolic link resolved; raises
      # when nothing is there.
      # @rbs path: String
      def real_path(path)
        raise NotImplementedError, "FilePort#real_path"
      end

      # Creates one directory; raises when it exists or its parent does not.
      #: (String) -> void
      def mkdir(path)
        raise NotImplementedError, "FilePort#mkdir"
      end

      # Creates one directory as mkdir does, openable by its owner alone
      # (mode 0700, before the umask), for a state directory that names
      # the files a user opened.
      #: (String) -> void
      def mkdir_private(path)
        raise NotImplementedError, "FilePort#mkdir_private"
      end

      # Renames a file or a directory; raises when from is missing.
      #: (String, String) -> void
      def rename(from, to)
        raise NotImplementedError, "FilePort#rename"
      end

      # Deletes a file, a symbolic link, or an empty directory, never
      # recursively; raises for a directory with entries.
      #: (String) -> void
      def delete(path)
        raise NotImplementedError, "FilePort#delete"
      end

      # Returns the absolute path of the working directory.
      # @rbs skip
      def cwd
        raise NotImplementedError, "FilePort#cwd"
      end

      # Returns the absolute path of the user's home directory, "" when
      # there is none.
      # @rbs skip
      def home
        raise NotImplementedError, "FilePort#home"
      end
    end
  end
end
