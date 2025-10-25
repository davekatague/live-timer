#!/usr/bin/env python3
"""
Text Chunker - Split text into manageable chunks for clipboard operations
"""

import sys
import json
import os
from pathlib import Path


class TextChunker:
    def __init__(self, max_chars=4000, overlap=100):
        """
        Initialize the text chunker.

        Args:
            max_chars (int): Maximum characters per chunk
            overlap (int): Number of characters to overlap between chunks
        """
        self.max_chars = max_chars
        self.overlap = overlap
        self.chunks = []
        self.current_index = 0

    def chunk_text(self, text):
        """Split text into chunks with overlap."""
        if not text:
            return []

        chunks = []
        start = 0
        text_length = len(text)

        while start < text_length:
            # Calculate end position
            end = start + self.max_chars

            # If this isn't the last chunk, try to break at a natural boundary
            if end < text_length:
                # Try to break at paragraph, sentence, or word boundary
                chunk_text = text[start:end]

                # Look for paragraph break (double newline)
                last_para = chunk_text.rfind('\n\n')
                if last_para > self.max_chars * 0.5:
                    end = start + last_para + 2
                else:
                    # Look for sentence break
                    last_sentence = max(
                        chunk_text.rfind('. '),
                        chunk_text.rfind('! '),
                        chunk_text.rfind('? ')
                    )
                    if last_sentence > self.max_chars * 0.5:
                        end = start + last_sentence + 2
                    else:
                        # Look for word boundary
                        last_space = chunk_text.rfind(' ')
                        if last_space > self.max_chars * 0.5:
                            end = start + last_space + 1

            chunks.append(text[start:end])

            # Move start position, accounting for overlap
            if end < text_length:
                start = end - self.overlap
            else:
                start = text_length

        self.chunks = chunks
        return chunks

    def save_chunks(self, output_file='chunks.json'):
        """Save chunks to a JSON file."""
        data = {
            'total_chunks': len(self.chunks),
            'current_index': 0,
            'chunks': self.chunks,
            'max_chars': self.max_chars,
            'overlap': self.overlap
        }

        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)

        return output_file

    @staticmethod
    def load_chunks(input_file='chunks.json'):
        """Load chunks from a JSON file."""
        with open(input_file, 'r', encoding='utf-8') as f:
            data = json.load(f)

        chunker = TextChunker(
            max_chars=data.get('max_chars', 4000),
            overlap=data.get('overlap', 100)
        )
        chunker.chunks = data['chunks']
        chunker.current_index = data.get('current_index', 0)

        return chunker

    def get_next_chunk(self, state_file='chunks.json'):
        """Get the next chunk and update the state file."""
        if not self.chunks:
            # Try to load from file
            if os.path.exists(state_file):
                loaded = self.load_chunks(state_file)
                self.chunks = loaded.chunks
                self.current_index = loaded.current_index
            else:
                return None

        if self.current_index >= len(self.chunks):
            self.current_index = 0  # Loop back to start

        chunk = self.chunks[self.current_index]
        self.current_index += 1

        # Update state file
        self.save_state(state_file)

        return chunk

    def save_state(self, state_file='chunks.json'):
        """Save current state to file."""
        data = {
            'total_chunks': len(self.chunks),
            'current_index': self.current_index,
            'chunks': self.chunks,
            'max_chars': self.max_chars,
            'overlap': self.overlap
        }

        with open(state_file, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)

    def get_status(self):
        """Get current chunking status."""
        return {
            'total_chunks': len(self.chunks),
            'current_chunk': self.current_index,
            'remaining': len(self.chunks) - self.current_index,
            'progress': f"{self.current_index}/{len(self.chunks)}"
        }


def main():
    """Command-line interface for the text chunker."""
    if len(sys.argv) < 2:
        print("""
Text Chunker - Split and manage text chunks

Usage:
    python chunker.py split <input_file> [max_chars] [overlap]
        Split text file into chunks

    python chunker.py next
        Get the next chunk (prints to stdout)

    python chunker.py status
        Show current chunking status

    python chunker.py reset
        Reset to first chunk

    python chunker.py list
        List all chunks with indices

Examples:
    python chunker.py split document.txt 4000 100
    python chunker.py next
    python chunker.py status
""")
        sys.exit(1)

    command = sys.argv[1].lower()

    if command == 'split':
        if len(sys.argv) < 3:
            print("Error: Please provide input file")
            sys.exit(1)

        input_file = sys.argv[2]
        max_chars = int(sys.argv[3]) if len(sys.argv) > 3 else 4000
        overlap = int(sys.argv[4]) if len(sys.argv) > 4 else 100

        if not os.path.exists(input_file):
            print(f"Error: File '{input_file}' not found")
            sys.exit(1)

        with open(input_file, 'r', encoding='utf-8') as f:
            text = f.read()

        chunker = TextChunker(max_chars=max_chars, overlap=overlap)
        chunks = chunker.chunk_text(text)
        chunker.save_chunks()

        print(f"✓ Split into {len(chunks)} chunks")
        print(f"  Saved to: chunks.json")
        print(f"  Max chars: {max_chars}")
        print(f"  Overlap: {overlap} chars")

    elif command == 'next':
        if not os.path.exists('chunks.json'):
            print("Error: No chunks file found. Run 'split' first.")
            sys.exit(1)

        chunker = TextChunker.load_chunks()
        chunk = chunker.get_next_chunk()

        if chunk:
            print(chunk, end='')  # Print without newline for clean piping
        else:
            print("No chunks available", file=sys.stderr)
            sys.exit(1)

    elif command == 'status':
        if not os.path.exists('chunks.json'):
            print("Error: No chunks file found. Run 'split' first.")
            sys.exit(1)

        chunker = TextChunker.load_chunks()
        status = chunker.get_status()

        print(f"Status: {status['progress']}")
        print(f"  Total chunks: {status['total_chunks']}")
        print(f"  Current: {status['current_chunk']}")
        print(f"  Remaining: {status['remaining']}")

    elif command == 'reset':
        if not os.path.exists('chunks.json'):
            print("Error: No chunks file found. Run 'split' first.")
            sys.exit(1)

        chunker = TextChunker.load_chunks()
        chunker.current_index = 0
        chunker.save_state()

        print("✓ Reset to first chunk")

    elif command == 'list':
        if not os.path.exists('chunks.json'):
            print("Error: No chunks file found. Run 'split' first.")
            sys.exit(1)

        chunker = TextChunker.load_chunks()

        for i, chunk in enumerate(chunker.chunks, 1):
            current = "→ " if i == chunker.current_index + 1 else "  "
            preview = chunk[:60].replace('\n', ' ')
            if len(chunk) > 60:
                preview += "..."
            print(f"{current}[{i}] ({len(chunk)} chars) {preview}")

    else:
        print(f"Error: Unknown command '{command}'")
        sys.exit(1)


if __name__ == '__main__':
    main()
