const Note = require("../models/note");

// Get all notes for a specific user
const get_all_notes = async (req, res) => {
  try {
    const userId = req.user.userId;
    const notes = await Note.find({ userId }).sort({ createdAt: -1 });
    res.json({ content: notes });
  } catch (error) {
    console.error("Error fetching notes:", error);
    res.status(500).json({ error: "Error fetching notes" });
  }
};

// Add a new note
const add_note = async (req, res) => {
  try {
    const { title, details } = req.body;
    const userId = req.user.userId;

    if (!title || !details) {
      return res.status(400).json({ error: "Title and details are required" });
    }

    const note = new Note({
      title,
      details,
      userId,
    });

    await note.save();
    res.status(201).json({ message: "Note added successfully", note });
  } catch (error) {
    console.error("Error adding note:", error);
    res.status(500).json({ error: "Error adding note" });
  }
};

// Get a single note
const get_one_note = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.userId;

    const note = await Note.findOne({ _id: id, userId });
    if (!note) {
      return res.status(404).json({ error: "Note not found" });
    }
    res.json({ content: note });
  } catch (error) {
    console.error("Error fetching note:", error);
    res.status(500).json({ error: "Error fetching note" });
  }
};

// Update a note
const update_note = async (req, res) => {
  try {
    const { id } = req.params;
    const { title, details } = req.body;
    const userId = req.user.userId;

    const note = await Note.findOne({ _id: id, userId });
    if (!note) {
      return res.status(404).json({ error: "Note not found" });
    }

    if (title) note.title = title;
    if (details) note.details = details;

    await note.save();
    res.json({ message: "Note updated successfully", note });
  } catch (error) {
    console.error("Error updating note:", error);
    res.status(500).json({ error: "Error updating note" });
  }
};

// Delete a note
const delete_note = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.userId;

    const note = await Note.findOneAndDelete({ _id: id, userId });
    if (!note) {
      return res.status(404).json({ error: "Note not found" });
    }
    res.json({ message: "Note deleted successfully" });
  } catch (error) {
    console.error("Error deleting note:", error);
    res.status(500).json({ error: "Error deleting note" });
  }
};

module.exports = {
  get_all_notes,
  add_note,
  get_one_note,
  update_note,
  delete_note,
};
