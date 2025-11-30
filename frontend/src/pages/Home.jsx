import React, { useEffect, useState } from "react";
import AddNote from "../components/AddNote";
import NoteCard from "../components/NoteCard";
import axios from "axios";
import { useAuth } from "../context/AuthContext";

export default function Home() {
    const msgStyle = {
        justifyContent: "center",
        display: "flex",
        alignItems: "center",
        height: "50vh",
        color: "#aaa",
        letterSpacing: "1px",
        fontSize: "1.3em",
    };
    const [notes, setNotes] = useState([]);
    const [loading, setLoading] = useState(true);
    const { user } = useAuth();
    const API_URL = import.meta.env.VITE_API_URL || "http://localhost:3000";

    useEffect(() => {
        const fetchNotes = () => {
            setLoading(true);
            axios
                .get(`${API_URL}/allNotes`)
                .then((res) => {
                    if (res.data.content) {
                        setNotes(res.data.content);
                    } else {
                        setNotes([]);
                    }
                })
                .catch((err) => {
                    console.log(err);
                    setNotes([]);
                })
                .finally(() => {
                    setLoading(false);
                });
        };
        fetchNotes();
    }, [API_URL]);

    if (loading) {
        return (
            <div className="loading-container">
                <div className="loading-spinner"></div>
                <p>Loading your notes...</p>
            </div>
        );
    }

    return (
        <div>
            <h1 className="headline">
                Welcome back, <span>{user?.username}</span>! ✨
            </h1>
            <p className="subtitle">Save and organize your thoughts here</p>

            <div className="cards">
                {notes && notes.length > 0 ? (
                    notes.map((note) => (
                        <NoteCard key={note._id} note={note} />
                    ))
                ) : (
                    <p style={msgStyle}>No Notes To Show. Create your first note!</p>
                )}
            </div>
            <AddNote />
        </div>
    );
}
