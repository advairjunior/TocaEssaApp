using System.Collections;
using System.Collections.Concurrent;
using System.Diagnostics.CodeAnalysis;
using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

/// Os pedidos por id e também por show. Toda gravação e remoção passa por
/// aqui, então o índice nunca fica para trás: [DoShow] devolve os pedidos
/// de um show sem percorrer os de todos os outros.
public sealed class TabelaDePedidos : IReadOnlyDictionary<Guid, PedidoMusical>
{
    private readonly ConcurrentDictionary<Guid, PedidoMusical> _todos = new();
    private readonly ConcurrentDictionary<Guid, ConcurrentDictionary<Guid, PedidoMusical>> _porShow = new();

    public PedidoMusical this[Guid id]
    {
        get => _todos[id];
        set
        {
            if (_todos.TryGetValue(id, out var antes) && antes.ApresentacaoId != value.ApresentacaoId)
                TirarDoShow(antes);
            _todos[id] = value;
            _porShow.GetOrAdd(value.ApresentacaoId, _ => new())[id] = value;
        }
    }

    public IEnumerable<PedidoMusical> DoShow(Guid apresentacaoId) =>
        _porShow.TryGetValue(apresentacaoId, out var doShow) ? doShow.Values : [];

    public bool TryRemove(Guid id, [MaybeNullWhen(false)] out PedidoMusical removido)
    {
        if (!_todos.TryRemove(id, out removido)) return false;
        TirarDoShow(removido);
        return true;
    }

    private void TirarDoShow(PedidoMusical pedido)
    {
        if (_porShow.TryGetValue(pedido.ApresentacaoId, out var doShow))
            doShow.TryRemove(pedido.Id, out _);
    }

    public IEnumerable<PedidoMusical> Values => _todos.Values;
    public IEnumerable<Guid> Keys => _todos.Keys;
    public int Count => _todos.Count;
    public bool ContainsKey(Guid id) => _todos.ContainsKey(id);

    public bool TryGetValue(Guid id, [MaybeNullWhen(false)] out PedidoMusical pedido) =>
        _todos.TryGetValue(id, out pedido);

    public IEnumerator<KeyValuePair<Guid, PedidoMusical>> GetEnumerator() => _todos.GetEnumerator();
    IEnumerator IEnumerable.GetEnumerator() => GetEnumerator();
}
