import { useState } from "react";
import {ethers} from "ethers";

const useWallet = () => {
    const [account, setAccount] = useState(null);
    const [provider, setProvider] = useState(null);
    const [signer, setSigner] = useState(null);

    const connectWallet = async () => {
        if (!window.ethereum) return alert("Please install MetaMask");{
            try {
                const provider = new ethers.providers.BrowerProvider(window.ethereum);
                const accounts = await window.ethereum.request({method: "eth_requestAccounts"});
                const signer = provider.getSigner();
                setAccount(accounts[0]);
                setProvider(provider);
                setSigner(signer);
            } catch (error) {
                console.error("Error connecting to wallet:", error);
                throw error;

            }
        }
    };
            

};