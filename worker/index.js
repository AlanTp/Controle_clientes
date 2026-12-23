export default {
    async fetch(request) {
        const url = new URL(request.url)

        if (url.pathname === '/api/saude') {
            return Response.json({ ok: true, servico: 'controle-clientes' })
        }

        if (url.pathname.startsWith('/api/')) {
            return Response.json({ erro: 'rota nao encontrada' }, { status: 404 })
        }

        return new Response(null, { status: 404 })
    },
}