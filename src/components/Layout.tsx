import { Outlet } from 'react-router-dom';
import { ShieldAlert } from 'lucide-react';

export default function Layout() {
    return (
        <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column' }}>
            <header style={{ 
                height: 70, borderBottom: '1px solid var(--border)', 
                display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                padding: '0 32px', background: 'rgba(15, 15, 20, 0.8)', backdropFilter: 'blur(20px)'
            }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                    <ShieldAlert size={28} color="var(--accent)" style={{ filter: 'drop-shadow(0 0 10px rgba(230,57,70,0.5))' }} />
                    <h1 style={{ fontSize: 20, fontWeight: 800, margin: 0 }}>
                        Pride <span style={{ color: 'var(--accent)' }}>P2P</span>
                    </h1>
                </div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
                    <span style={{ fontSize: 13, color: 'var(--text-muted)' }}>Módulo de Escrow Experimental</span>
                </div>
            </header>

            <main style={{ flex: 1, padding: '32px', maxWidth: 1200, margin: '0 auto', width: '100%' }}>
                <Outlet />
            </main>
        </div>
    );
}
