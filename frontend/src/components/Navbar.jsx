import React from "react";

const Navbar = () => {
    return (
        <nav className="bg-white shadow-md p-4">
            <div className="container mx-auto flex justify-between items-center">
                <h1 className="text-2xl font-bold text-indigo-800">SmartStore</h1>
                <div className="flex space-x-4">
                    <a href="#" className="text-gray-600 hover:text-indigo-800 mx-2">Home</a>
                    <a href="#" className="text-gray-600 hover:text-indigo-800 mx-2">Products</a>
                    <a href="#" className="text-gray-600 hover:text-indigo-800 mx-2">About</a>
                </div>
                <div className="flex items-center space-x-4">
                    <button className="relative p-2 text-gray-700 hover:text-indigo-800">
                        <svg xmlns="http://www.w3.org/2000/svg" className="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13l-2.293 2.293c-.63.63-.184 1.707.707 1.707H17m0 0a2 2 0 100 4 2 2 0 000-4zm-8 2a2 2 0 11-4 0 2 2 0 014 0z" />
                    </svg>
                    <span className="absolute -top-1 -right-1 bg-red-500 text-white text-xs font-bold px-1 rounded-full">3</span>
                    </button>
                    <button className="bg-indigo-600 text-white px-4 py-2 rounded hover:bg-indigo-700">Connect Wallet</button>
                </div>
            </div>
        </nav>
    );
};

export default Navbar;