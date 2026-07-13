import { useState } from "react";

const initialTasks = [ {
  name: "Water the plants",
  done: true,
}, {
  name: "Reply to invoices",
  done: false,
}, {
  name: "Book dentist appointment",
  done: false,
} ]

function App() {
  const [tasks] = useState(initialTasks);

  return (
    <main>
      <h1>Tasks</h1>
      <ul>
        {tasks.map((task) => (
          <li key={task.name}>{task.name}</li>
        ))}
      </ul>
    </main>
  );
}

export default App;
