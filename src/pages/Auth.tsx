

export default function Auth() {
    return (
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', height: '100vh', background: 'var(--bg-base)' }}>
            <div className="glass-card" style={{ padding: 40, width: 400, textAlign: 'center' }}>
                <h2 style={{ fontSize: 24, fontWeight: 800, marginBottom: 8, color: 'var(--text-primary)' }}>Acesso Restrito</h2>
                <p style={{ fontSize: 13, color: 'var(--text-secondary)', marginBottom: 32 }}>Login na Plataforma P2P</p>
                <button 
                    style={{ width: '100%', padding: '12px', background: 'var(--accent)', color: '#fff', borderRadius: 8, fontWeight: 700, border: 'none', cursor: 'pointer' }}
                >
                    Acessar Fake Demo
                </button>
            </div>
        </div>
    );
}
