document.addEventListener("DOMContentLoaded", async () => {
    const chartContainer = document.getElementById("chart-container");
    const tableBody = document.querySelector("#stats-table tbody");
    const loading = document.getElementById("loading");

    try {
        const response = await fetch("/api/data");
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        const data = await response.json();

        // Ordenar datos si no lo están
        data.sort((a, b) => b.cantidad - a.cantidad);

        // Encontrar valor máximo para la escala del gráfico
        const maxVal = Math.max(...data.map(item => item.cantidad));

        // Limpiar contenedor
        chartContainer.innerHTML = '';
        tableBody.innerHTML = '';
        loading.classList.add('hidden');
        chartContainer.classList.remove('hidden');

        data.forEach(item => {
            // Crear fila de tabla
            const tr = document.createElement("tr");
            tr.innerHTML = `<td>${item.estado}</td><td>${item.cantidad}</td>`;
            tableBody.appendChild(tr);

            // Crear barra de gráfico
            const row = document.createElement("div");
            row.className = "chart-bar-row";

            const percentage = (item.cantidad / maxVal) * 100;

            row.innerHTML = `
                <div class="chart-label" title="${item.estado}">${item.estado}</div>
                <div class="chart-bar-area" title="${item.cantidad} reportes">
                    <div class="chart-bar" style="width: ${percentage}%; background-color: ${getColor(percentage)};">
                        ${percentage > 10 ? item.cantidad : ''}
                    </div>
                </div>
            `;
            chartContainer.appendChild(row);
        });

    } catch (error) {
        console.error("Error fetching data:", error);
        loading.textContent = "Error al cargar los datos. Verifique que el servidor Java esté corriendo y el pipeline haya generado stats.json.";
        loading.style.color = "red";
    }
});

function getColor(percentage) {
    // Generar gradiente de color basado en la intensidad
    if (percentage > 80) return "#c0392b"; // Rojo intenso
    if (percentage > 50) return "#e67e22"; // Naranja
    if (percentage > 20) return "#f1c40f"; // Amarillo
    return "#27ae60"; // Verde
}
