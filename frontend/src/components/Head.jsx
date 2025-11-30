import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import Swal from 'sweetalert2';

export default function Head() {
  const { user, logout, isAuthenticated } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    Swal.fire({
      title: 'Are you sure?',
      text: 'You will be logged out of your account',
      icon: 'warning',
      showCancelButton: true,
      confirmButtonColor: '#f5400f',
      cancelButtonColor: '#6c757d',
      confirmButtonText: 'Yes, log me out',
    }).then((result) => {
      if (result.isConfirmed) {
        logout();
        Swal.fire({
          icon: 'success',
          title: 'Logged out!',
          text: 'You have been successfully logged out.',
          timer: 1500,
          showConfirmButton: false,
        });
        navigate('/login');
      }
    });
  };

  if (!isAuthenticated) {
    return null;
  }

  return (
    <nav>
      <div className="logo">
        <Link to={'/'} className="logo-link">
          <h2>📝 NoteApp</h2>
        </Link>
      </div>
      <div className="nav-user-section">
        <span className="nav-username">👤 {user?.username}</span>
        <button onClick={handleLogout} className="logout-btn">
          Logout
        </button>
      </div>
    </nav>
  );
}
