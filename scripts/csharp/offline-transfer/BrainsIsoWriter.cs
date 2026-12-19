using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;

// Operation BRAINS
// Offline Transfer Image Stream Writer
//
// Adapted from the original implementation.
// Public version requires independent validation.

public static class BrainsIsoWriter
{
    private const int BufferSize = 1024 * 1024;

    public static void Save(object source, string path)
    {
        // Validate input parameters.

        if (source == null)
        {
            throw new ArgumentNullException("source");
        }

        if (string.IsNullOrWhiteSpace(path))
        {
            throw new ArgumentException(
                "An output file path is required.",
                "path"
            );
        }

        IStream stream = source as IStream;

        if (stream == null)
        {
            throw new ArgumentException(
                "Source must implement the COM IStream interface.",
                "source"
            );
        }

        // Resolve and validate the output location.

        string outputPath = Path.GetFullPath(path);
        string outputDirectory = Path.GetDirectoryName(outputPath);

        if (!Directory.Exists(outputDirectory))
        {
            throw new DirectoryNotFoundException(
                "The output directory does not exist."
            );
        }

        // Allocate managed and unmanaged buffers.

        byte[] buffer = new byte[BufferSize];
        IntPtr count = Marshal.AllocHGlobal(sizeof(int));

        try
        {
            // Reset the source stream position.

            stream.Seek(0, 0, IntPtr.Zero);

            // Create a new file without overwriting existing files.

            using (FileStream file = new FileStream(
                outputPath,
                FileMode.CreateNew,
                FileAccess.Write,
                FileShare.None))
            {
                while (true)
                {
                    Marshal.WriteInt32(count, 0);

                    stream.Read(
                        buffer,
                        buffer.Length,
                        count
                    );

                    int bytesRead = Marshal.ReadInt32(count);

                    // Validate the reported read length.

                    if (bytesRead < 0 || bytesRead > buffer.Length)
                    {
                        throw new IOException(
                            "Invalid stream read length."
                        );
                    }

                    // Stop when the end of the stream is reached.

                    if (bytesRead == 0)
                    {
                        break;
                    }

                    file.Write(buffer, 0, bytesRead);
                }

                file.Flush();
            }
        }
        finally
        {
            // Release unmanaged memory.

            Marshal.FreeHGlobal(count);
        }
    }
}
