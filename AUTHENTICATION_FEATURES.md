# Authentication Features - MERN Notes App

## Overview

The MERN Notes App has been upgraded with a complete authentication system including login, registration, and logout functionality. The application now features a beautiful, modern UI design with user-specific note management.

## New Features

### 🔐 Authentication System

1. **User Registration**
   - Create new accounts with username, email, and password
   - Password validation (minimum 6 characters)
   - Email validation
   - Automatic login after registration

2. **User Login**
   - Secure login with email and password
   - JWT token-based authentication
   - Persistent sessions (7-day token expiration)
   - Password visibility toggle

3. **User Logout**
   - Secure logout functionality
   - Session cleanup
   - Redirect to login page

### 🎨 Modern UI Design

- **Beautiful Authentication Pages**
  - Modern, clean login and registration forms
  - Animated background decorations
  - Smooth transitions and hover effects
  - Responsive design for all devices

- **Enhanced Application UI**
  - Modern card-based design for notes
  - Gradient accents and smooth shadows
  - Improved typography with Inter and Poppins fonts
  - Hover effects and animations
  - Better spacing and layout

### 🔒 Security Features

- Password hashing with bcrypt
- JWT token authentication
- Protected routes
- User-specific note isolation
- Secure API endpoints

## Backend Changes

### New Dependencies

```json
{
  "bcryptjs": "^2.4.3",
  "jsonwebtoken": "^9.0.2"
}
```

### New Files

- `server/models/user.js` - User model with username, email, and password
- `server/middleware/auth.js` - JWT authentication middleware
- `server/controllers/authController.js` - Authentication controllers (register, login, getCurrentUser)

### Updated Files

- `server/models/note.js` - Added `userId` field for user association
- `server/controllers/noteController.js` - Updated to filter notes by user
- `server/routes/routes.js` - Added auth routes and protected note routes

### API Endpoints

#### Public Endpoints
- `POST /register` - Register new user
- `POST /login` - Login user
- `GET /health` - Health check

#### Protected Endpoints (Require JWT Token)
- `GET /me` - Get current user info
- `GET /allNotes` - Get all notes for current user
- `POST /addNote` - Add new note
- `GET /noteDetails/:id` - Get specific note
- `PATCH /updateNote/:id` - Update note
- `DELETE /deleteNote/:id` - Delete note

## Frontend Changes

### New Files

- `frontend/src/context/AuthContext.jsx` - Authentication context provider
- `frontend/src/pages/Login.jsx` - Login page
- `frontend/src/pages/Register.jsx` - Registration page
- `frontend/src/components/ProtectedRoute.jsx` - Route protection component

### Updated Files

- `frontend/src/App.jsx` - Added AuthProvider and authentication routes
- `frontend/src/components/Head.jsx` - Added logout functionality and user display
- `frontend/src/pages/Home.jsx` - Updated to use authentication and API_URL
- `frontend/src/index.css` - Complete redesign with modern styling
- All pages updated to use `API_URL` environment variable

### Environment Variables

Create a `.env` file in the frontend directory:

```env
VITE_API_URL=http://localhost:3000
```

## Setup Instructions

### 1. Install Backend Dependencies

```bash
cd server
npm install
```

This will install the new dependencies:
- `bcryptjs` - Password hashing
- `jsonwebtoken` - JWT token management

### 2. Configure Environment Variables

Add to `server/.env`:

```env
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
dbURL=your_mongodb_uri_here
PORT=3000
```

### 3. Install Frontend Dependencies

Frontend dependencies remain the same. No new packages needed.

### 4. Configure Frontend Environment

Create `frontend/.env`:

```env
VITE_API_URL=http://localhost:3000
```

### 5. Start the Application

```bash
# Start backend
cd server
npm run dev

# Start frontend (in another terminal)
cd frontend
npm run dev
```

## Usage

### Registration

1. Navigate to `/register`
2. Fill in:
   - Username (min 3 characters)
   - Email address
   - Password (min 6 characters)
   - Confirm password
3. Click "Sign Up"
4. Automatically redirected to home page after successful registration

### Login

1. Navigate to `/login`
2. Enter:
   - Email address
   - Password
3. Click "Sign In"
4. Redirected to home page after successful login

### Logout

1. Click "Logout" button in the navigation bar
2. Confirm logout in the popup
3. Automatically redirected to login page

### Creating Notes

- All notes are now user-specific
- Each user can only see and manage their own notes
- Notes are automatically associated with the logged-in user

## Design Features

### Color Scheme

- Primary: `#f5400f` (Orange-red)
- Background: `#f4f0e4` (Cream)
- Text: `#2d3748` (Dark gray)
- Secondary Text: `#718096` (Medium gray)

### Typography

- Headers: Poppins (Bold, 700)
- Body: Inter (Regular, 400-600)
- Smooth font rendering

### Animations

- Smooth transitions on hover
- Floating background decorations
- Slide-up animations on page load
- Button press effects

### Responsive Design

- Mobile-first approach
- Adaptive layouts for tablets and desktops
- Touch-friendly buttons and inputs

## Security Best Practices

1. **Password Security**
   - Passwords are hashed using bcrypt
   - Minimum 6 characters required
   - Never stored in plain text

2. **Token Security**
   - JWT tokens expire after 7 days
   - Tokens stored in localStorage
   - Tokens verified on every protected route

3. **Route Protection**
   - All note routes require authentication
   - Unauthenticated users redirected to login
   - Protected routes check token validity

4. **API Security**
   - All protected endpoints verify JWT token
   - User can only access their own notes
   - Server-side validation for all inputs

## Migration Notes

### Existing Data

If you have existing notes in your database:

1. Existing notes won't have a `userId` field
2. You'll need to either:
   - Migrate existing notes to a specific user
   - Start fresh with new user accounts
   - Update existing notes to include `userId`

### Database Schema Changes

The note schema now includes:
```javascript
{
  title: String,
  details: String,
  userId: ObjectId (required, references User)
}
```

## Troubleshooting

### Login Not Working

1. Check that backend is running on port 3000
2. Verify JWT_SECRET is set in backend .env
3. Check browser console for errors
4. Verify email and password are correct

### Notes Not Showing

1. Ensure you're logged in
2. Check that notes have `userId` field
3. Verify API_URL is correct in frontend .env
4. Check backend logs for errors

### Token Expired

- If token expires, user will be redirected to login
- Simply log in again to get a new token
- Tokens last for 7 days

## Next Steps

Potential enhancements:
- Email verification
- Password reset functionality
- Social login (Google, GitHub)
- Profile management
- Note sharing between users
- Search and filter functionality

---

**Last Updated**: 2024
**Version**: 2.0 with Authentication

