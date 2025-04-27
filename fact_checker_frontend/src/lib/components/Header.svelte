<script lang="ts">
  let isAuthenticated = false;
  let username = "Guest";

  function handleLogin() {
    alert("Login functionality not implemented yet.");
  }

  function handleLogout() {
     alert("Logout functionality not implemented yet.");
  }
</script>

<div class="navbar bg-base-200 shadow-md mb-6">
  <div class="flex-1">
    <a href="/" class="btn btn-ghost text-xl normal-case">Fact Checker</a>
  </div>
  <div class="flex-none gap-2">
     <!-- Theme Changer (Optional but nice with DaisyUI) -->
     <select class="select select-sm" data-choose-theme>
        <option disabled selected>Theme</option>
        <option value="light">Light</option>
        <option value="dark">Dark</option>
        <option value="cupcake">Cupcake</option>
        <option value="cyberpunk">Cyberpunk</option>
        <option value="synthwave">Synthwave</option>
    </select>

    <!-- Auth Placeholder Section -->
    {#if isAuthenticated}
      <div class="dropdown dropdown-end">
        <div  class="btn btn-ghost btn-circle avatar">
          <div class="w-10 rounded-full ring ring-primary ring-offset-base-100 ring-offset-2">
            <span class="text-xl flex items-center justify-center h-full">{username.charAt(0)}</span>
          </div>
        </div>
        <ul class="mt-3 z-[1] p-2 shadow menu menu-sm dropdown-content bg-base-100 rounded-box w-52">
          <li>
            <a class="justify-between" href="#profile">
              Profile
              <span class="badge">New</span>
            </a>
          </li>
          <li><a href="#settings">Settings</a></li>
          <li><button onclick={handleLogout}>Logout</button></li>
        </ul>
      </div>
    {:else}
      <button class="btn btn-primary btn-sm" onclick={handleLogin}>
        Login / Sign Up
      </button>
    {/if}
    <!-- End Auth Placeholder -->
  </div>
</div>

<svelte:head>
   <!-- Simple script for DaisyUI theme changer -->
   <script src="https://cdn.jsdelivr.net/npm/theme-change@2.0.2/index.js" defer></script>
</svelte:head>